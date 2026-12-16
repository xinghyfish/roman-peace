"""Synthesize short sounds used for the indoor interactions and domestic animals."""
from pathlib import Path
import numpy as np
import wave
dest=Path(__file__).resolve().parent.parent / 'audio'
sr=24000
rng=np.random.default_rng(170)
def tone(t,f):
    return np.sin(2*np.pi*np.cumsum(f+np.zeros_like(t))/sr)
def noise(t,cut):
    f=np.fft.rfftfreq(len(t),1/sr)
    n=np.fft.irfft(np.fft.rfft(rng.normal(size=len(t)))*np.exp(-(f/cut)**3),len(t))
    return n/n.std()
def save(name,samples):
    with wave.open(str(dest/(name+'.wav')),'wb') as a:
        a.setparams((1,2,sr,0,"NONE","not compressed"))
        a.writeframes((np.clip(samples,-1,1)*32000).astype('<i2').tobytes())
t=np.arange(sr)/sr
env=np.sin(np.pi*t)**.8
p=28+2*np.sin(2*np.pi*t*1.45)
save('purr',env*(.48+.48*tone(t,p))**1.75*(.24*tone(t,4*p)+.12*noise(t,480)+.09*tone(t,p*6)))
y=np.zeros_like(t)
for start,pitch in [(0,325),(.286,378)]:
    s=np.clip(t-start,0,.22)
    fund= pitch*(.82+.57*np.exp(-((s-.052)/.04)**2)-s*1.52)
    y+=np.sin(np.pi*s/.22)**1.8 * (.18*tone(t,fund)+.10*tone(t,1.99*fund)+.085*noise(t,1270)+.035*tone(t,3.1*fund))
save('bark',y)
save('pot',np.exp(-9*t)*(.26*tone(t,671)+.13*tone(t,1180)+.08*tone(t,1619))*(1-np.exp(-700*t)))
save('seat',np.exp(-19*t)*(.18*noise(t,380)+.14*tone(t,115))+.049*np.exp(-((t-.13)/.06)**2)*tone(t,340-810*t))
splash=.04*noise(t,2900)*np.exp(-((t-.17)/.18)**2)
for i in range(40):
    delay=rng.uniform(0,.5)
    s=np.clip(t-delay,0,.16)
    splash+=.058*tone(t,rng.uniform(450,1760)+3100*s)*np.exp(-49*s)*(1-np.exp(-400*s))
save('splash',splash)
