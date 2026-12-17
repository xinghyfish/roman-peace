"""Seamless rain, evening insects and a distant roll of thunder, synthesized at 24 kHz."""
from pathlib import Path
import wave
import numpy as np
sr=24000
rng=np.random.default_rng(145)
dest=Path(__file__).resolve().parent.parent/'audio'
def save(name,samples):
    with wave.open(str(dest/(name+'.wav')),'wb') as a:
        a.setparams((1,2,sr,0,"NONE","not compressed"))
        a.writeframes((np.clip(samples,-1,1)*32000).astype('<i2').tobytes())
def band(n,low,high):
    f=np.fft.rfftfreq(n,1/sr)
    x=np.fft.irfft(np.fft.rfft(rng.normal(size=n))*np.exp(-(f/high)**3)*(1-np.exp(-(f/low)**2)),n)
    return x/x.std()
t=np.arange(sr*12)/sr
rain=.125*band(len(t),220,4800)+.072*band(len(t),95,1250)
for j in range(790):
    start=rng.integers(0,len(t))
    age=np.arange(2300)/sr
    hz=rng.uniform(530,2960)
    drop=np.sin(2*np.pi*hz*(age+.9*age*age))*np.exp(-rng.uniform(56,169)*age)*(1-np.exp(-620*age))
    rain[(start+np.arange(len(age)))%len(t)]+=drop*rng.uniform(.04,.29)
save("rain",rain*(.85+.12*np.sin(2*np.pi*t/12)+.04*np.cos(2*np.pi*t/3)))
night=band(len(t),150,1400)*.017
for hz,interval,start,volume in [(3370,1.53,.08,.087),(2930,2.11,.88,.048),(3990,.86,.23,.028)]:
    beat=(t+start)%interval
    fade=np.sin(np.pi*np.clip(beat/.3,0,1))
    trill=np.sin(np.pi*beat*16)**6
    night+=volume*np.sin(2*np.pi*hz*t+3*np.sin(t*13))*fade*trill
save("night",night*np.minimum(1,np.minimum(t,12-t)*5))
t=np.arange(sr*5)/sr
env=(1-np.exp(-t*10))*np.exp(-t*.84)*np.minimum(1,(5-t)*3)
save("thunder",env*(.29*band(len(t),35,135)+.13*band(len(t),67,440)*np.exp(-t*.8))*(.92+.24*np.sin(t*9)+.16*np.sin(t*5)))
