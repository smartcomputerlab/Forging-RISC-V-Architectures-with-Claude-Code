// The whole MicroPython system as hardware, cycle by cycle (CXXRTL, from the Chisel Verilog): MpySoC with the
// board parameters (25 MHz, 115200 baud, SDRAM initialisation 200 us), an SDRAM model (same rules as
// src/test/scala/rv32i/SdramModel.scala), the SPI flash holding the flash file, and the UART output on stdout.
// UART1 (to the ESP32) decoded, each line printed; and two serial senders: after the first prompt "> ", the
// "ESP32" sends WEB_LINE (default "200000 3.5 20") on UART1's receive pin; after the next prompt, USB_LINE (default
// "10000 5 3") is typed on the terminal's receive pin. (An SHT40 model also sits on the I2C lines; NO_SHT40=1: without.) A trap that returns to the boot ROM prints mcause / mepc / mtval and the
// last fetch addresses.
//   build/hwsim FLASH.bin [cycles]          TRACE_FROM=cycle TRACE="ic hit,core fetchPc" ... : signal trace
//   LIST="ic " build/hwsim x                list the signal names containing "ic "
// HDMI: the pixel clock (74 MHz, 74/25 of the system clock, edges interleaved in time) stays stopped until the
// terminal shows HDMI_AFTER (default "NTP sync", the clock's first stamp line); then HDMI_FRAMES frames (default 1.2)
// run and every pixel clock's TMDS words (3 x 10 bits) and DE/HSYNC/VSYNC go to HDMI_DUMP (default
// build/hdmi.dump: 8 bytes a pixel clock), for tools/hdmi_decode.py. The clock's ESP32-C3: once the terminal shows
// ESP_AFTER (default "NTP clock:"), ESP_LINE (default a TIME line) is sent on UART1's receive pin.
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <vector>
#include <map>
#include <string>
#include <cstring>
#include <cmath>
#include <algorithm>
#include "build/soc.cc"
using namespace cxxrtl_design;

struct Sdram {
  std::map<uint64_t,uint16_t> mem; std::map<long,uint16_t> drive;
  int openRow[4]={-1,-1,-1,-1}; long activeAt[4]={-1000,-1000,-1000,-1000}; long apAt[4]={-1,-1,-1,-1};
  long k=-1; int mode=-1; long reads=0,writes=0,refreshes=0,lastRef=-1,maxGap=0; int errs=0;
  static uint64_t key(int b,int r,int c){return ((uint64_t)b<<22)|((uint64_t)r<<9)|c;}
  void err(const char*s){ if(errs++<20) printf("SDRAM cycle %ld: %s\n",k,s); }
  // returns -1 for high impedance
  int cycle(bool csN,bool rasN,bool casN,bool weN,int a,int ba,int dqm,int dqOut,bool dqOe){
    k++;
    for(int b=0;b<4;b++) if(apAt[b]>=0&&k>=apAt[b]){openRow[b]=-1;apAt[b]=-1;}
    int out=-1; auto it=drive.find(k); if(it!=drive.end()){out=it->second;drive.erase(it); if(dqOe) err("bus conflict");}
    if(csN) return out;
    int col=a&0x1ff; bool ap=a&0x400;
    if(mode>=0&&lastRef>=0){long g=k-lastRef; if(g>maxGap)maxGap=g; if(g>195){err("refresh gap");lastRef=k;}}
    if(!rasN&&casN&&weN){ if(openRow[ba]>=0) err("ACTIVE on open bank"); openRow[ba]=a; activeAt[ba]=k; }
    else if(rasN&&!casN&&weN){ if(openRow[ba]<0) err("READ closed"); else { reads++; int st=col&~7;
        for(int i=0;i<8;i++){ auto f=mem.find(key(ba,openRow[ba],st+((col+i)&7))); drive[k+1+i]= f==mem.end()?0:f->second; }
        if(ap) apAt[ba]=k+8; } }
    else if(rasN&&!casN&&!weN){ if(!dqOe) err("WRITE without data"); if(openRow[ba]<0) err("WRITE closed"); else { writes++;
        uint64_t kk=key(ba,openRow[ba],col); uint16_t old=mem.count(kk)?mem[kk]:0;
        uint16_t lo=(dqm&1)?(old&0xff):(dqOut&0xff), hi=(dqm&2)?(old&0xff00):(dqOut&0xff00); mem[kk]=hi|lo; if(ap) apAt[ba]=k+2; } }
    else if(!rasN&&casN&&!weN){ if(ap) for(int b=0;b<4;b++) openRow[b]=-1; else openRow[ba]=-1; }
    else if(!rasN&&!casN&&weN){ if(mode>=0) refreshes++; lastRef=k; for(int b=0;b<4;b++) if(openRow[b]>=0) err("REFRESH with open bank"); }
    else if(!rasN&&!casN&&!weN){ mode=a; lastRef=k; if(a!=0x223) err("mode"); }
    return out;
  }
  uint32_t word(uint32_t addr){ auto hw=[&](uint32_t x)->uint32_t{auto f=mem.find(key((x>>10)&3,(x>>12)&0x1fff,(x>>1)&0x1ff)); return f==mem.end()?0:f->second;};
    return hw(addr)|(hw(addr+2)<<16); }
};

struct Flash {
  std::vector<uint8_t> d; bool sel=false,last=false; int bits=0,rx=0,tx=0xff,txBit=7,pending=-1,cmd=-1,n=0; uint32_t addr=0; long nread=0;
  int byteOut(){ if(cmd==3&&n>=3){ int v= addr<d.size()?d[addr]:0xff; addr++; nread++; return v;} return 0xff; }
  bool step(bool csN,bool sck,bool mosi){
    if(csN){sel=false;last=sck;return true;}
    if(!sel){sel=true;bits=0;rx=0;cmd=-1;n=0;addr=0;tx=0xff;txBit=7;pending=-1;}
    if(sck&&!last){ rx=(rx<<1)|mosi; if(++bits==8){ if(cmd<0)cmd=rx; else if(cmd==3&&n<3){addr=(addr<<8)|rx;n++;} bits=0;rx=0; pending=byteOut(); } }
    if(!sck&&last){ if(pending>=0){tx=pending;txBit=7;pending=-1;} else txBit=(txBit+7)%8; }
    last=sck; return (tx>>txBit)&1;
  }
};

cxxrtl::debug_items items; std::vector<std::string> tnames;
static uint32_t rd(const std::string&n){ uint32_t v=0; for(auto &it: items.at(n)){ if(it.outline) it.outline->eval(); v|=(uint32_t)it.curr[0]<<it.lsb_at; } return v; }
// SHT40 at 0x44 on the I2C lines (open drain): command 0xFD (measure), then 6 bytes T, CRC, RH, CRC.
struct Sht40 {
  bool lastScl=true,lastSda=true,active=false,reading=false,drive=false,mAck=true; int bitc=0,sh=0,nbytes=0,idx=0; uint8_t out[6]; long cmds=0;
  static uint8_t crc8(uint8_t a,uint8_t b){ uint8_t c=0xff; for(uint8_t d: {a,b}){ c^=d; for(int i=0;i<8;i++) c= c&0x80? (uint8_t)((c<<1)^0x31) : (uint8_t)(c<<1);} return c; }
  void set(double t,double rh){ int rt=(int)((t+45)*65535/175+0.5), rr=(int)((rh+6)*65535/125+0.5);
    out[0]=rt>>8; out[1]=rt&255; out[2]=crc8(out[0],out[1]); out[3]=rr>>8; out[4]=rr&255; out[5]=crc8(out[3],out[4]); }
  // the bus levels now (with this device's own drive included); updates the drive for the next cycle
  void step(bool scl,bool sda){
    if(scl&&lastScl&&lastSda&&!sda){ active=true; reading=false; bitc=0; sh=0; nbytes=0; drive=false; }        // START
    else if(scl&&lastScl&&!lastSda&&sda){ active=false; drive=false; }                                          // STOP
    else if(active&&scl&&!lastScl){ if(bitc<8){ if(!reading) sh=(sh<<1)|sda; } else if(reading) mAck=!sda; bitc++; }
    else if(active&&!scl&&lastScl){
      if(bitc==8){ if(!reading){ bool ack;
          if(nbytes==0){ ack=(sh>>1)==0x44; if(ack&&(sh&1)) { reading=true; idx=0; } }
          else { ack=true; if(sh==0xfd) cmds++; }
          nbytes++; drive=ack; if(!ack) active=false; }
        else { drive=false; idx++; } }                            // our byte is out: the master acknowledges
      else if(bitc==9){ bitc=0; sh=0;
        if(reading){ if(idx>0&&!mAck){ active=false; drive=false; } else if(idx>=6){ drive=false; } else drive=!((out[idx]>>7)&1); }
        else drive=false; }
      else if(reading&&bitc<8){ drive=!((out[idx]>>(7-bitc))&1); }
    }
    lastScl=scl; lastSda=sda; }
};

// one serial line into a receive pin: 8N1 at Div cycles per bit
struct SerialOut {
  std::string q; int bit=-1, cnt=0; int div;
  explicit SerialOut(int d): div(d) {}
  void send(const std::string&s){ q+=s; }
  bool step(){                                   // the line level this cycle
    if(bit<0){ if(q.empty()) return true; bit=0; cnt=div; }
    bool v = bit==0 ? false : bit<=8 ? ((q[0]>>(bit-1))&1) : true;
    if(--cnt==0){ cnt=div; if(++bit==10){ bit=-1; q.erase(0,1); } }
    return v; }
};

int main(int argc,char**argv){
  long maxCycles = argc>2? atol(argv[2]) : 60000000;
  FILE*f=fopen(argv[1],"rb"); Flash fl; { int c; while((c=fgetc(f))!=EOF) fl.d.push_back(c); fclose(f); }
  p_MpySoC top; Sdram sd; Sht40 sht; sht.set(23.45,41.27);
  bool noSensor=getenv("NO_SHT40")!=nullptr;
  bool busy1=false; int cnt1=0,bit1=0,sh1=0; std::string esp, espLine; int espLines=0;
  SerialOut toUsb(217), toEsp(217); int stage=0;
  std::string espAfter = getenv("ESP_AFTER") ? getenv("ESP_AFTER") : "NTP clock:";
  std::string espSend = getenv("ESP_LINE") ? getenv("ESP_LINE") : "TIME 2026-12-07 14:05:09 0 CET +60 3";
  std::string hdmiAfter = getenv("HDMI_AFTER") ? getenv("HDMI_AFTER") : "NTP sync";
  double hdmiFrames = getenv("HDMI_FRAMES") ? atof(getenv("HDMI_FRAMES")) : 1.2;
  FILE*dump = fopen(getenv("HDMI_DUMP") ? getenv("HDMI_DUMP") : "build/hdmi.dump", "wb");
  bool espSent=false, pixOn=false; long pixCycles=0, pixWanted=(long)(hdmiFrames*1650*750);
  const double SysPs=40000.0, PixPs=1e6/74.0; double tPix=0;   // the next pixel clock rising edge (ps)
  std::string webLine = getenv("WEB_LINE") ? getenv("WEB_LINE") : "200000 3.5 20";
  std::string usbLine = getenv("USB_LINE") ? getenv("USB_LINE") : "10000 5 3";
  top.debug_info(&items, nullptr, "");
  if(getenv("LIST")){ for(auto &kv: items.table) if(kv.first.find(getenv("LIST"))!=std::string::npos) printf("%s\n",kv.first.c_str()); return 0; }
  if(getenv("TRACE")){ std::string t=getenv("TRACE"); size_t p=0; while(p<t.size()){ size_t q=t.find(',',p); if(q==std::string::npos) q=t.size(); tnames.push_back(t.substr(p,q-p)); p=q+1; } } const int Div=217;
  top.p_io__uartRx.set<bool>(true); top.p_io__i2c__scl.set<bool>(true); top.p_io__i2c__sda.set<bool>(true);
  top.p_reset.set<bool>(true);
  for(int i=0;i<4;i++){ top.p_clock.set<bool>(false); top.step(); top.p_clock.set<bool>(true); top.step(); }
  top.p_io__pixRst.set<bool>(true);
  top.p_reset.set<bool>(false);
  bool busy=false; int cnt=0,bit=0,sh=0; std::string uart; bool inSdram=false; int traps=0;
  uint32_t ring[64]; int rp=0; uint32_t lastPc=0;
  for(long cyc=0;cyc<maxCycles;cyc++){
    int drv=sd.cycle(top.p_io__sdram__csN.get<bool>(),top.p_io__sdram__rasN.get<bool>(),top.p_io__sdram__casN.get<bool>(),top.p_io__sdram__weN.get<bool>(),
      top.p_io__sdram__a.get<int>(),top.p_io__sdram__ba.get<int>(),top.p_io__sdram__dqm.get<int>(),top.p_io__sdram__dqOut.get<int>(),top.p_io__sdram__dqOe.get<bool>());
    top.p_io__sdram__dqIn.set<uint16_t>(drv<0? (uint16_t)rand() : drv);
    top.p_io__flash__miso.set<bool>(fl.step(top.p_io__flash__csN.get<bool>(),top.p_io__flash__sck.get<bool>(),top.p_io__flash__mosi.get<bool>()));
    top.p_io__uartRx.set<bool>(toUsb.step()); top.p_io__uart1Rx.set<bool>(toEsp.step());
    static size_t seenLen=0; if(uart.size()!=seenLen){ seenLen=uart.size(); size_t np=0, at=0; while((at=uart.find("\n> ",at))!=std::string::npos){ np++; at++; }
        if(!espSent && uart.find(espAfter)!=std::string::npos){ espSent=true; toEsp.send(espSend+"\n");
        printf("\n[ESP32-C3 -> UART1: \"%s\"]\n",espSend.c_str()); }
      if(!pixOn && espSent && uart.find(hdmiAfter, uart.find(espAfter))!=std::string::npos){ pixOn=true; tPix=cyc*SysPs;
        printf("\n[cycle %ld: the pixel clock starts, %.1f frames to %s]\n",cyc,hdmiFrames,getenv("HDMI_DUMP")?getenv("HDMI_DUMP"):"build/hdmi.dump"); }
      if(false && stage==0 && np>=1){ stage=1; toEsp.send(webLine+"\n"); printf("\n[ESP32 -> UART1: \"%s\"]\n",webLine.c_str()); }
      else if(stage==1 && np>=2){ stage=2; toUsb.send(usbLine+"\r"); printf("\n[typed on USB: \"%s\"]\n",usbLine.c_str()); } }
    { bool t1=top.p_io__uart1Tx.get<bool>();          // UART1 to the ESP32-C3: decoded, each line printed
      if(!busy1){ if(!t1){busy1=true;cnt1=Div+Div/2-1;bit1=0;sh1=0;} }
      else if(cnt1==0){ if(bit1<8){ if(t1) sh1|=1<<bit1; bit1++; cnt1=Div-1; } else { busy1=false; esp+=(char)sh1;
          if(sh1=='\n'){ printf("\n[UART1 -> ESP32-C3: \"%s\"]\n",espLine.c_str()); fflush(stdout); espLine.clear(); espLines++; } else espLine+=(char)sh1; } }
      else cnt1--; }
    { bool scl=!top.p_io__i2c__sclLow.get<bool>(), sda=!top.p_io__i2c__sdaLow.get<bool>() && !(sht.drive&&!noSensor);
      if(!noSensor) sht.step(scl,sda);
      sda=!top.p_io__i2c__sdaLow.get<bool>() && !(sht.drive&&!noSensor);
      top.p_io__i2c__scl.set<bool>(scl); top.p_io__i2c__sda.set<bool>(sda); }
    bool t=top.p_io__uartTx.get<bool>();
    if(!busy){ if(!t){busy=true;cnt=Div+Div/2-1;bit=0;sh=0;} }
    else if(cnt==0){ if(bit<8){ if(t) sh|=1<<bit; bit++; cnt=Div-1; } else { uart+=(char)sh; putchar(sh);
        if(sh=='\n'&&getenv("SPI_LOG")) printf("[cycle %ld]",cyc); fflush(stdout); busy=false; } }
    else cnt--;
    // the pixel clock's edges before this system clock edge (each: falling, rising; then the outputs are recorded)
    while(pixOn && tPix < (cyc+1)*SysPs){
      top.p_io__pixClk.set<bool>(false); top.step(); top.p_io__pixClk.set<bool>(true); top.step();
      if(pixCycles==4) top.p_io__pixRst.set<bool>(false);          // a few cycles of reset first
      uint16_t w[4]={ top.p_io__tmds__0.get<uint16_t>(), top.p_io__tmds__1.get<uint16_t>(), top.p_io__tmds__2.get<uint16_t>(),
        (uint16_t)(top.p_io__vidDe.get<bool>() | (top.p_io__vidHs.get<bool>()<<1) | (top.p_io__vidVs.get<bool>()<<2) | ((pixCycles<6)<<3)) };
      fwrite(w,2,4,dump); pixCycles++; tPix+=PixPs;
    }
    if(pixOn && pixCycles>=pixWanted){ printf("\n[%ld pixel clocks recorded]\n",pixCycles); break; }
    top.p_clock.set<bool>(false); top.step(); top.p_clock.set<bool>(true); top.step();
    uint32_t pc=top.p_core_2e_fetchPc.curr.get<uint32_t>();
    if(getenv("TRACE_FROM") && cyc>=atol(getenv("TRACE_FROM")) && cyc<atol(getenv("TRACE_FROM"))+120){
      printf("T %ld fetchPc %08x",cyc,pc);
      for(auto &n: tnames){ printf(" %s=%x", n.c_str(), rd(n)); } printf("\n"); }
    if(pc!=lastPc){ ring[rp++&63]=pc; lastPc=pc; }
    if(pc>=0x80000000u) inSdram=true;
    if(inSdram && pc<0x1000){
      inSdram=false; traps++;
      printf("\n*** cycle %ld: back in the ROM: mcause 0x%08x mepc 0x%08x mtval 0x%08x\n",cyc,
        top.p_core_2e_csr_2e_mcause.curr.get<uint32_t>(),top.p_core_2e_csr_2e_mepc.curr.get<uint32_t>(),top.p_core_2e_csr_2e_mtval.curr.get<uint32_t>());
      printf("last fetch PCs:"); for(int i=0;i<64;i++) printf(" %08x",ring[(rp+i)&63]); printf("\n");
      uint32_t e=top.p_core_2e_csr_2e_mepc.curr.get<uint32_t>();
      if(e>=0x80000000u){ printf("SDRAM words at mepc-8..: "); for(int i=-2;i<4;i++) printf(" %08x",sd.word(e-0x80000000u+4*i)); printf("\n"); }
      if(traps>=2) break;
    }
    if(cyc%5000000==0 && cyc) { fprintf(stderr,"[cycle %ld pc %08x sdram r %ld w %ld errs %d flash %ld]\n",cyc,pc,sd.reads,sd.writes,sd.errs,fl.nread); }
  }
  fclose(dump);
  printf("\nUART1 lines to the ESP32-C3: %d; SHT40 measure commands %ld\n",espLines,sht.cmds);
  printf("\nSDRAM reads %ld writes %ld refreshes %ld maxgap %ld errors %d\n",sd.reads,sd.writes,sd.refreshes,sd.maxGap,sd.errs);
}
