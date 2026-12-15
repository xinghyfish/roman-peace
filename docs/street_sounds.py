"""Synthesize loopable mono street sounds. Run with Python 3 and numpy."""
from pathlib import Path
import wave
import numpy as np

dest = Path(__file__).resolve().parent.parent / "audio"
sr = 24000
rng = np.random.default_rng(145)


def emit(name, samples):
    with wave.open(str(dest / (name + ".wav")), "wb") as audio:
        audio.setparams((1, 2, sr, 0, "NONE", "not compressed"))
        audio.writeframes((np.clip(samples, -1, 1)*32000).astype("<i2").tobytes())


def noise(n, low, high):
    frequencies = np.fft.rfftfreq(n, 1/sr)
    shape = np.exp(-(frequencies/high)**4) * (1-np.exp(-(frequencies/low)**2))
    values = np.fft.irfft(np.fft.rfft(rng.normal(size=n))*shape, n)
    return values / values.std()


n = sr * 8
t = np.arange(n)/sr
water = (.025*noise(n, 90, 580)+.013*noise(n, 500, 2800)+.005*noise(n, 2200, 7500))
water *= 1+.14*np.sin(t*2*np.pi*.875)+.09*np.sin(t*2*np.pi*1.75)
for _ in range(510):
    start = rng.integers(n)
    f = rng.uniform(390, 3100)
    dt = np.arange(int(sr*.14))/sr
    wavelet = np.sin(2*np.pi*f*(dt+dt**2*1.7))*(1-np.exp(-dt*410))*np.exp(-dt*rng.uniform(42, 119))
    water[(start+np.arange(len(dt)))%n] += rng.uniform(.014, .066) * wavelet
emit("fountain", water)

n = sr * 2
road = .008*noise(n,80,380)
for beat in (0,.134,.333,.48,.654,.80,.992,1.154,1.36,1.50,1.685,1.832):
    dt = np.arange(int(sr*.19))/sr
    thump = np.sin(2*np.pi*dt*rng.uniform(90,144)*(1-.86*dt))*.29+noise(len(dt),70,390)*.12
    clack = np.sin(2*np.pi*dt*rng.uniform(510,730))*.15+noise(len(dt),480,3400)*.14
    samples = (thump*np.exp(-dt*40)+clack*np.exp(-dt*125))*(1-np.exp(-dt*2200))
    road[(int(beat*sr)+np.arange(len(dt)))%n] += samples*rng.uniform(.63,1.)
emit("hooves",road)
