# clicks.py FILE.. : single steps that stand out of what is round them (second difference against its own level within 20 ms)
import wave, numpy as np, sys
def rd(p):
    w=wave.open(p); b=np.frombuffer(w.readframes(w.getnframes()),np.uint8).reshape(-1,3).astype(np.int32); x=(b[:,0]|(b[:,1]<<8)|(b[:,2]<<16)); x=np.where(x>=1<<23,x-(1<<24),x); return (x/float(1<<23)).reshape(-1,2)
for p in sys.argv[1:]:
    x=rd(p); found=[]
    for ch in range(2):
        d=np.abs(np.diff(x[:,ch],3)); n=960; m=len(d)//n; q=d[:m*n].reshape(m,n); med=np.sort(q,1)[:,int(n*0.95)]; med=np.maximum(np.maximum(med,np.roll(med,1)),np.maximum(np.roll(med,-1),1e-4)); r=q.max(1)/med; i=np.argsort(-r)[:6]; found+=[(float(r[k]),(k*n+int(q[k].argmax()))/48000) for k in i]
    found.sort(reverse=True); seen=[]
    for a,t in found:
        if all(abs(t-u)>0.03 for _,u in seen): seen.append((a,t))
    print(p.split('/')[-1],'  '.join(f'{t:.3f}s x{a:.1f}' for a,t in seen[:7]))
