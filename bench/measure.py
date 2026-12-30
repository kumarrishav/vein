"""Interleaved runs of each program: median time, spread, and peak memory."""
import os,sys,time,statistics as st,json
D=os.path.dirname(os.path.abspath(__file__)); N=int(sys.argv[1]) if len(sys.argv)>1 else 60
node=os.popen("command -v node").read().strip(); py=D+"/python/v/bin/python"
P={"(nothing: /usr/bin/true)":["/usr/bin/true"],"vein":[D+"/vein/greeter"],"Clap":[D+"/clap/target/release/greeter"],"Cobra":[D+"/cobra/greeter"],
"(empty Node program)":[node,"-e","0"],"Commander":[node,D+"/node/commander.js"],"yargs":[node,D+"/node/yargs.js"],"oclif":[node,D+"/oclif/m.js"],"Click":[py,D+"/python/click_m.py"],"Typer":[py,D+"/python/typer_m.py"]}
null=os.open("/dev/null",os.O_RDWR); fa=[(os.POSIX_SPAWN_DUP2,null,i) for i in (0,1,2)]
def once(a):
    t=time.perf_counter(); p=os.posix_spawn(a[0],a,os.environ,file_actions=fa); _,s,u=os.wait4(p,0); d=(time.perf_counter()-t)*1e3
    assert s==0,(a,s); return d,u.ru_maxrss/(1 if sys.platform=="darwin" else 1/1024)/1e6
for args in (["greet","Ann","--loud"],["--help"]):
    R={k:[] for k in P}
    for i in range(N+3):
        for k,c in P.items():
            r=once(c if k[0]=="(" else c+args)
            if i>=3: R[k].append(r)
    print("==",*args)
    for k,v in R.items():
        t=sorted(x[0] for x in v); print(f"{k:28} median {st.median(t):7.1f} ms   p10 {t[len(t)//10]:6.1f}  p90 {t[len(t)*9//10]:6.1f}   {st.median(x[1] for x in v):6.1f} MB")
