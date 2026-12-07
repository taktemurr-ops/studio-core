# hi.py <assets_dir> [files...] : her görsel için netleştirilmiş 3.0x sürüm üretir (assets_dir/3.0x/<ad>)
import sys,os,torch,numpy as np,time
from PIL import Image
from spandrel import ModelLoader
torch.set_num_threads(int(os.environ.get('THREADS','2')))
m=ModelLoader().load_from_file(os.environ.get('MODEL','/home/claude/up/x4a.pth')).model.eval()
def esr(im):
    t=torch.from_numpy(np.asarray(im.convert('RGB')).astype(np.float32)/255).permute(2,0,1)[None]
    H,W=t.shape[2:]; T=192; P=10; S=4; out=torch.zeros(1,3,H*S,W*S)
    with torch.no_grad():
        for y in range(0,H,T):
            for x in range(0,W,T):
                y0,x0=max(y-P,0),max(x-P,0); y1,x1=min(y+T+P,H),min(x+T+P,W)
                o=m(t[:,:,y0:y1,x0:x1]); hh,ww=min(T,H-y),min(T,W-x)
                out[:,:,y*S:(y+hh)*S,x*S:(x+ww)*S]=o[:,:,(y-y0)*S:(y-y0+hh)*S,(x-x0)*S:(x-x0+ww)*S]
    return Image.fromarray((out[0].permute(1,2,0).clamp(0,1).numpy()*255+.5).astype(np.uint8))
def flat(im):
    a=np.asarray(im.convert('L')).astype(int); d=(np.abs(np.diff(a,axis=1))>3).mean(0); return float((d<0.02).mean())
d=sys.argv[1]; os.makedirs(d+'/3.0x',exist_ok=True)
files=sys.argv[2:] or sorted(f for f in os.listdir(d) if f.endswith(('.webp','.png','.jpg')) and not os.path.exists(f'{d}/3.0x/{f}'))
for f in files:
    t0=time.time(); im=Image.open(f'{d}/{f}'); W,H=im.size
    rgba=im.convert('RGBA'); src=Image.fromarray(np.asarray(rgba)[...,:3])
    k=2 if flat(im)>0.2 else 1
    if k>1: src=src.resize((W//k,H//k),Image.LANCZOS)
    big=esr(src).resize((W*3,H*3),Image.LANCZOS)
    if im.mode in('RGBA','LA','P'):
        al=rgba.getchannel('A').resize((W*3,H*3),Image.LANCZOS); big.putalpha(al)
    if f.endswith('.webp'): big.save(f'{d}/3.0x/{f}','WEBP',quality=90,method=5)
    else: big.save(f'{d}/3.0x/{f}',optimize=True)
    print(f,(W,H),'k',k,round(time.time()-t0),'s',flush=True)
