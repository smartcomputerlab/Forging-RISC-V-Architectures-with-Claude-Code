// The whole MicroPython system as hardware, cycle by cycle (CXXRTL, from the Chisel Verilog): MpySoC with the
// board parameters (25 MHz, 115200 baud, SDRAM initialisation 200 us), an SDRAM model (same rules as
// src/test/scala/rv32i/SdramModel.scala), the SPI flash holding the flash file, and the UART output on stdout.
// The SX1278 on the LoRa pins (packets printed with their settings) and an SHT40 on the I2C lines (23.45 C, 41.27 %);
// NO_LORA=1 / NO_SHT40=1: without them. A trap that returns to the boot ROM prints mcause / mepc / mtval and the
// last fetch addresses.
//   build/hwsim FLASH.bin [cycles]          TRACE_FROM=cycle TRACE="ic hit,core fetchPc" ... : signal trace
//   LIST="ic " build/hwsim x                list the signal names containing "ic "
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
// SX1278 at its pins (SPI mode 0 slave, RESET, DIO0), registers as in tools/sx1278model.py. A packet is recorded with
// its settings when TX starts; TxDone (RegIrqFlags bit 3, DIO0 if mapped) comes after the time on air.
struct Sx1278 {
  uint8_t regs[128]; uint8_t fifo[256]; bool sel=false,last=false; int bits=0,rx=0,tx=0,txBit=7,pending=-1; int addr=-1; bool wr=false;
  long txEnd=-1; long cyc=0; int errs=0; struct Pkt{ std::string text; std::string settings; long at; }; std::vector<Pkt> pkts;
  Sx1278(){ resetRegs(); }
  void resetRegs(){ memset(regs,0,sizeof regs); memset(fifo,0,sizeof fifo);
    int init[][2]={{0x01,0x09},{0x06,0x6c},{0x07,0x80},{0x09,0x4f},{0x0e,0x80},{0x1d,0x72},{0x1e,0x70},{0x21,0x08},{0x22,1},{0x39,0x12},{0x42,0x12}};
    for(auto&r:init) regs[r[0]]=r[1]; txEnd=-1; }
  void writeReg(int a,int v){
    if(a==0x12){ regs[0x12]&=~v; return; } if(a==0x42) return;
    if(a==0x01){ int old=regs[1]; if(((old^v)&0x80)&&(old&7)){ errs++; printf("\n[SX1278: LoRa mode changed outside sleep]\n"); v=(v&0x7f)|(old&0x80);} regs[1]=v;
      if((v&0x80)&&(v&7)==3) startTx(); return; }
    regs[a]=v; }
  void startTx(){
    int n=regs[0x22], base=regs[0x0e]; std::string t; for(int k=0;k<n;k++) t+=(char)fifo[(base+k)&255];
    long frf=(regs[6]<<16)|(regs[7]<<8)|regs[8]; int sf=regs[0x1e]>>4, bwi=regs[0x1d]>>4, cr=(regs[0x1d]>>1)&7, crc=(regs[0x1e]>>2)&1;
    static const double bws[]={7800,10400,15600,20800,31250,41700,62500,125000,250000,500000};
    double bw=bwi<10?bws[bwi]:125000, ts=(1<<sf)/bw; int pre=(regs[0x20]<<8)|regs[0x21];
    double nsym=8+std::max(std::ceil((8.0*n-4*sf+28+16*crc-20*(regs[0x1d]&1))/(4.0*sf))*(cr+4),0.0);
    double toa=(pre+4.25+nsym)*ts; txEnd=cyc+(long)(toa*25e6);
    char b[200]; snprintf(b,sizeof b,"%.3f MHz SF%d BW %.0f kHz CR 4/%d CRC %d sync 0x%02x PA 0x%02x, %.1f ms on air",frf*32.0/524288,sf,bw/1000,cr+4,crc,regs[0x39],regs[9],toa*1e3);
    pkts.push_back({t,b,cyc}); printf("\n[LoRa packet %zu: \"%s\"  (%s)]\n",pkts.size(),t.c_str(),b); fflush(stdout); }
  int nlog=0;
  int byteDone(int b){                           // a byte received; returns the byte to send next
    if(getenv("SPI_LOG") && nlog++<400) printf("[spi %ld: %02x]\n",cyc,b);
    if(addr<0){ addr=b&0x7f; wr=b&0x80; return addr==0&&!wr? fifo[regs[0x0d]] : regs[addr]; }
    if(addr==0){ if(wr) fifo[regs[0x0d]]=b; regs[0x0d]++; return fifo[regs[0x0d]]; }
    if(wr) writeReg(addr,b); addr=(addr+1)&0x7f; return regs[addr]; }
  bool dio0(){ return (regs[0x12]&8) && (regs[0x40]>>6)==1; }
  bool step(bool nss,bool sck,bool mosi,bool rstN){
    cyc++;
    if(txEnd>=0&&cyc>=txEnd){ txEnd=-1; regs[0x12]|=8; regs[1]=(regs[1]&~7)|1; }
    if(!rstN){ resetRegs(); sel=false; last=sck; return true; }
    if(nss){ sel=false; last=sck; return true; }                       // MISO not driven: pulled up
    if(!sel){ sel=true; bits=0; rx=0; addr=-1; tx=0; txBit=7; pending=-1; }
    if(sck&&!last){ rx=(rx<<1)|mosi; if(++bits==8){ pending=byteDone(rx&255); bits=0; rx=0; } }
    if(!sck&&last){ if(pending>=0){ tx=pending; txBit=7; pending=-1; } else txBit=(txBit+7)%8; }
    last=sck; return (tx>>txBit)&1; }
};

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

int main(int argc,char**argv){
  long maxCycles = argc>2? atol(argv[2]) : 60000000;
  FILE*f=fopen(argv[1],"rb"); Flash fl; { int c; while((c=fgetc(f))!=EOF) fl.d.push_back(c); fclose(f); }
  p_MpySoC top; Sdram sd; Sx1278 radio; Sht40 sht; sht.set(23.45,41.27);
  bool noRadio=getenv("NO_LORA")!=nullptr, noSensor=getenv("NO_SHT40")!=nullptr;
  top.debug_info(&items, nullptr, "");
  if(getenv("LIST")){ for(auto &kv: items.table) if(kv.first.find(getenv("LIST"))!=std::string::npos) printf("%s\n",kv.first.c_str()); return 0; }
  if(getenv("TRACE")){ std::string t=getenv("TRACE"); size_t p=0; while(p<t.size()){ size_t q=t.find(',',p); if(q==std::string::npos) q=t.size(); tnames.push_back(t.substr(p,q-p)); p=q+1; } } const int Div=217;
  top.p_io__uartRx.set<bool>(true); top.p_io__i2c__scl.set<bool>(true); top.p_io__i2c__sda.set<bool>(true);
  top.p_reset.set<bool>(true);
  for(int i=0;i<4;i++){ top.p_clock.set<bool>(false); top.step(); top.p_clock.set<bool>(true); top.step(); }
  top.p_reset.set<bool>(false);
  bool busy=false; int cnt=0,bit=0,sh=0; std::string uart; bool inSdram=false; int traps=0;
  uint32_t ring[64]; int rp=0; uint32_t lastPc=0;
  for(long cyc=0;cyc<maxCycles;cyc++){
    int drv=sd.cycle(top.p_io__sdram__csN.get<bool>(),top.p_io__sdram__rasN.get<bool>(),top.p_io__sdram__casN.get<bool>(),top.p_io__sdram__weN.get<bool>(),
      top.p_io__sdram__a.get<int>(),top.p_io__sdram__ba.get<int>(),top.p_io__sdram__dqm.get<int>(),top.p_io__sdram__dqOut.get<int>(),top.p_io__sdram__dqOe.get<bool>());
    top.p_io__sdram__dqIn.set<uint16_t>(drv<0? (uint16_t)rand() : drv);
    top.p_io__flash__miso.set<bool>(fl.step(top.p_io__flash__csN.get<bool>(),top.p_io__flash__sck.get<bool>(),top.p_io__flash__mosi.get<bool>()));
    { bool m=radio.step(top.p_io__lora__nss.get<bool>(),top.p_io__lora__sck.get<bool>(),top.p_io__lora__mosi.get<bool>(),top.p_io__lora__rst.get<bool>());
      top.p_io__lora__miso.set<bool>(noRadio? true : m); top.p_io__lora__dio0.set<bool>(noRadio? false : radio.dio0()); }
    { bool scl=!top.p_io__i2c__sclLow.get<bool>(), sda=!top.p_io__i2c__sdaLow.get<bool>() && !(sht.drive&&!noSensor);
      if(!noSensor) sht.step(scl,sda);
      sda=!top.p_io__i2c__sdaLow.get<bool>() && !(sht.drive&&!noSensor);
      top.p_io__i2c__scl.set<bool>(scl); top.p_io__i2c__sda.set<bool>(sda); }
    bool t=top.p_io__uartTx.get<bool>();
    if(!busy){ if(!t){busy=true;cnt=Div+Div/2-1;bit=0;sh=0;} }
    else if(cnt==0){ if(bit<8){ if(t) sh|=1<<bit; bit++; cnt=Div-1; } else { uart+=(char)sh; putchar(sh);
        if(sh=='\n'&&getenv("SPI_LOG")) printf("[cycle %ld]",cyc); fflush(stdout); busy=false; } }
    else cnt--;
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
  printf("\nLoRa packets %zu, SX1278 model errors %d; SHT40 measure commands %ld\n",radio.pkts.size(),radio.errs,sht.cmds);
  printf("\nSDRAM reads %ld writes %ld refreshes %ld maxgap %ld errors %d\n",sd.reads,sd.writes,sd.refreshes,sd.maxGap,sd.errs);
}
