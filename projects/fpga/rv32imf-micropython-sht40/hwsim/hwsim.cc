// The whole MicroPython system as hardware, cycle by cycle (CXXRTL, from the Chisel Verilog): MpySoC with the
// board parameters (25 MHz, 115200 baud, SDRAM initialisation 200 us), an SDRAM model (same rules as
// src/test/scala/rv32i/SdramModel.scala), the SPI flash holding the flash file, and the UART output on stdout.
// A trap that returns to the boot ROM prints mcause / mepc / mtval and the last fetch addresses.
//   build/hwsim FLASH.bin [cycles]          TRACE_FROM=cycle TRACE="ic hit,core fetchPc" ... : signal trace
//   LIST="ic " build/hwsim x                list the signal names containing "ic "
#include <cstdio>
#include <cstdint>
#include <cstdlib>
#include <vector>
#include <map>
#include <string>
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
int main(int argc,char**argv){
  long maxCycles = argc>2? atol(argv[2]) : 60000000;
  FILE*f=fopen(argv[1],"rb"); Flash fl; { int c; while((c=fgetc(f))!=EOF) fl.d.push_back(c); fclose(f); }
  p_MpySoC top; Sdram sd;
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
    bool t=top.p_io__uartTx.get<bool>();
    if(!busy){ if(!t){busy=true;cnt=Div+Div/2-1;bit=0;sh=0;} }
    else if(cnt==0){ if(bit<8){ if(t) sh|=1<<bit; bit++; cnt=Div-1; } else { uart+=(char)sh; putchar(sh); fflush(stdout); busy=false; } }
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
  printf("\nSDRAM reads %ld writes %ld refreshes %ld maxgap %ld errors %d\n",sd.reads,sd.writes,sd.refreshes,sd.maxGap,sd.errs);
}
