"""Original lyre study and incidental sounds. Rebuild with numpy and scipy."""
from pathlib import Path
import numpy as np
from scipy.signal import butter,sosfilt
from scipy.io.wavfile import write
PATH=Path(__file__).resolve().parent.parent/'audio'
sr=24000
rng=np.random.default_rng(145)
def time(n):return np.arange(int(sr*n))/sr
def noise(n,hz):
    a=sosfilt(butter(2,hz,fs=sr,output='sos'),rng.normal(0,1,n))
    return a/max(.0001,a.std())
def out(name,sound):
    write(PATH/(name+'.wav'),sr,(np.clip(sound,-1,1)*31000).astype('<i2'))
def hz(note):return 440*2**((note-69)/12)
def pluck(key,dur=3):
    t=time(dur)
    w=hz(key)*2*np.pi*t
    a=sum(np.sin(w*k*(1+0.00008*k*k)+rng.uniform(-.15,.15))*vol*np.exp(-(1.7+.66*k)*t*3/dur) for k,vol in enumerate([0,1,.37,.29,.085,.097,.035,.04]))
    return (a+.05*noise(len(t),4200)*np.exp(-t*48))*(1-np.exp(-t*240))*np.minimum(1,(dur-t)*10)
pulse=0.37
n=round(sr*16*12*pulse)
music=np.zeros((n,2))
def add(note,s,amp,pan=0,d=3):
    x=pluck(note,d)*amp
    inds=(np.arange(len(x))+int(sr*s))%n
    music[inds,:]+=x[:,None]*np.array([1-pan,1+pan])[None,:]
chords=[(50,57,62,65),(48,55,60,64),(46,53,62,65),(45,52,60,64),(50,57,62,65),(53,60,65,69),(48,55,62,67),(45,52,61,64),
(46,53,62,65),(48,55,60,67),(50,57,65,69),(43,50,58,62),(46,53,62,65),(48,55,64,67),(45,52,61,67),(50,57,62,65)]
phrases=[[(2,69),(5,72),(6,74),(10,76)],[(0,76),(4,72),(8,67)],[(2,69),(4,70),(6,69),(9,65)],[(0,64),(6,69)],[],[(0,72),(4,77),(6,76),(9,72)],[(0,74),(5,72),(7,67)],[(2,69),(8,64)],[(0,65),(4,69),(6,70),(10,74)],[(0,72),(6,67),(9,64)],[(0,65),(4,69),(8,74)],[(2,70),(4,69),(6,67)],[(0,65),(6,62)],[(0,64),(3,67),(6,72),(10,70)],[(0,69),(5,67),(9,64)],[(0,62)]]
for i,c in enumerate(chords):
    for step,j in [(0,0),(3,1),(5,2),(7,3),(10,1)]:
        if step==10 and i%3==1:continue
        add(c[j],(12*i+step)*pulse,.074 if j==0 else .044,-.24,3.8)
    for step,k in phrases[i]:add(k,(12*i+step)*pulse+rng.uniform(.01,.05),.067,.23,3.1)
for delay,g in [(.13,.12),(.236,.10),(.44,.14),(.69,.08),(.92,.05), (1.4,.05)]:
    music+=np.roll(music[:,::-1],int(sr*delay),axis=0)*g
out('sol',music)
for i in range(3):
    t=time(.19)
    out('step%d'%i, (.08*noise(len(t),390+i*40)*np.exp(-39*t)+.027*noise(len(t),3200)*np.exp(-31*t))*(1-np.exp(-t*500)))
for name,chord in [('hello',[76,81]),('door',[57,64,69,72]),('map',[62,69]),('page',[74])]:
    out(name,sum(np.roll(pluck(k,1.7),int(i*sr*.074))*.108 for i,k in enumerate(chord)))
t=time(19)
air=noise(len(t),610)*.0055+noise(len(t),4100)*.0011
for i in [1.1,1.3,5.1,5.46,5.65,12.4,12.8,13.05,16.8]:
    tt=time(.16)
    freq=rng.uniform(1640,2350)+400*np.sin(tt*31)
    air[int(i*sr):int(i*sr)+len(tt)]+=.018*np.sin(np.cumsum(freq)*2*np.pi/sr)*np.sin(np.pi*tt/.16)**2
air[:1200]*=np.linspace(0,1,1200);air[-1200:]*=np.linspace(1,0,1200)
out('air',air)
