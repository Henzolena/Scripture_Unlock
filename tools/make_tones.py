"""Make the app's 10 alarm sounds from scratch (pure synthesis, no samples).

Run:  python3 tools/make_tones.py OUTDIR
Writes OUTDIR/<name>.wav (mono, 44.1 kHz, 16-bit). Convert each to .caf with:
    afconvert -f caff -d ima4 OUTDIR/<name>.wav Scripture_Unlock/Resources/Sounds/<name>.caf
We made these sounds ourselves, so no licence applies. Keep each under 30 seconds.
"""
import sys, os
import numpy as np
from scipy.io import wavfile

SR = 44100
rng = np.random.default_rng(7)


def t_of(sec):
    return np.arange(int(sec * SR)) / SR


def env_ad(n, attack=0.005, decay=0.08):
    """Attack then exponential decay, n samples."""
    t = np.arange(n) / SR
    a = np.clip(t / attack, 0, 1)
    return a * np.exp(-t / decay)


def env_gate(n, attack=0.004, release=0.01):
    t = np.arange(n) / SR
    a = np.clip(t / attack, 0, 1)
    r = np.clip((n / SR - t) / release, 0, 1)
    return a * r


def place(buf, clip, at):
    i = int(at * SR)
    j = min(len(buf), i + len(clip))
    buf[i:j] += clip[: j - i]


def bell(freq, dur, partials, decay):
    """Additive bell. partials: list of (ratio, amp, decay_scale)."""
    t = t_of(dur)
    out = np.zeros_like(t)
    for ratio, amp, dscale in partials:
        out += amp * np.sin(2 * np.pi * freq * ratio * t + rng.uniform(0, 6.28)) * np.exp(-t / (decay * dscale))
    out *= np.clip(t / 0.002, 0, 1)
    tail = min(len(t), int(0.03 * SR))
    out[-tail:] *= np.linspace(1, 0, tail)  # no click where the clip ends
    return out


def finish(x, peak_db=-1.0, fade=0.03):
    x = x - np.mean(x)
    n = int(fade * SR)
    x[:n] *= np.linspace(0, 1, n)
    x[-n:] *= np.linspace(1, 0, n)
    x = x / np.max(np.abs(x))
    # Bells and chimes are mostly quiet tails; gently saturate them so they wake
    # people as well as the beeps do, without hard clipping.
    g = 1.0
    while np.sqrt(np.mean(np.tanh(g * x) ** 2) / np.tanh(g) ** 2) < 0.28 and g < 3.0:
        g += 0.1
    x = np.tanh(g * x) / np.tanh(g)
    return x * 10 ** (peak_db / 20)


def ramp(dur, start=0.45, end=1.0, over=8.0):
    """Gentle volume rise over `over` seconds."""
    t = t_of(dur)
    return start + (end - start) * np.clip(t / over, 0, 1)


# ---------------------------------------------------------------- the sounds

def digital():
    # Clean double beeps, getting a little louder.
    dur = 15.0
    buf = np.zeros(int(dur * SR))
    beep = lambda: (np.sin(2 * np.pi * 1760 * t_of(0.09)) * 0.8 + 0.2 * np.sin(2 * np.pi * 3520 * t_of(0.09))) * env_gate(int(0.09 * SR))
    t = 0.0
    while t < dur - 0.5:
        place(buf, beep(), t)
        place(buf, beep(), t + 0.15)
        t += 1.0
    return buf * ramp(dur, 0.55)


def classic_beep():
    # Four fast beeps, then a pause, like a bedside clock.
    dur = 24.0
    buf = np.zeros(int(dur * SR))
    f = 2400
    beep_t = t_of(0.07)
    # Band-limited square wave (odd harmonics below 20 kHz), so nothing aliases.
    sq = sum(np.sin(2 * np.pi * f * h * beep_t) / h for h in range(1, int(20000 / f) + 1, 2)) * 4 / np.pi
    beep = (0.6 * sq + 0.4 * np.sin(2 * np.pi * f * beep_t)) * env_gate(len(beep_t), 0.002, 0.005)
    t = 0.0
    while t < dur - 1.0:
        for k in range(4):
            place(buf, beep, t + k * 0.13)
        t += 1.0
    return buf * ramp(dur, 0.6, 1.0, 6)


def ringer(rate=18, on=2.2, off=0.9, dur=26.0, freqs=(2350, 2650)):
    # A hammer striking two small bells very fast.
    buf = np.zeros(int(dur * SR))
    parts = [(1.0, 1.0, 1.0), (2.76, 0.5, 0.5), (5.40, 0.25, 0.3), (8.93, 0.12, 0.2)]
    strikes = [bell(f, 0.35, parts, 0.12) for f in freqs]
    t = 0.0
    while t < dur - 0.5:
        s = t
        k = 0
        while s < min(t + on, dur - 0.4):
            place(buf, strikes[k % 2] * rng.uniform(0.85, 1.0), s)
            s += 1.0 / rate
            k += 1
        t += on + off
    return buf


def alarm_clock():
    return ringer() * ramp(26.0, 0.6, 1.0, 6)


def loud_clock():
    return ringer(rate=22, on=3.0, off=0.6, dur=29.0, freqs=(2900, 3300))


def morning_bells():
    # Rising chimes on a major pentatonic scale.
    dur = 29.0
    buf = np.zeros(int(dur * SR))
    parts = [(1.0, 1.0, 1.0), (2.0, 0.35, 0.6), (3.0, 0.15, 0.4), (4.2, 0.08, 0.25)]
    base = 523.25  # C5
    scale = [0, 2, 4, 7, 9, 12, 14, 16]
    pattern = [0, 2, 4, 5, 3, 4, 6, 7]
    t = 0.0
    while t < dur - 2.5:
        for i, step in enumerate(pattern):
            f = base * 2 ** (scale[step] / 12)
            place(buf, bell(f, 2.2, parts, 0.7) * (0.75 + 0.03 * i), t + i * 0.22)
        t += 2.8
    return buf * ramp(dur, 0.4, 1.0, 12)


def marimba_note(freq, dur=0.9):
    t = t_of(dur)
    x = (np.sin(2 * np.pi * freq * t) * np.exp(-t / 0.28)
         + 0.25 * np.sin(2 * np.pi * freq * 4.0 * t) * np.exp(-t / 0.05)
         + 0.08 * np.sin(2 * np.pi * freq * 9.9 * t) * np.exp(-t / 0.02))
    return x * np.clip(t / 0.003, 0, 1)


def gentle_rise():
    # A soft marimba phrase that starts quiet and grows.
    dur = 17.0
    buf = np.zeros(int(dur * SR))
    base = 392.0  # G4
    phrase = [0, 4, 7, 12, 7, 4, 7, 12, 16, 12]
    times = [0, .25, .5, .75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5]
    t = 0.0
    while t < dur - 3.0:
        for st, at in zip(phrase, times):
            place(buf, marimba_note(base * 2 ** (st / 12)), t + at)
        t += 3.3
    return buf * ramp(dur, 0.25, 1.0, 14)


def sweep(f_of_t, dur, bright=0.3):
    t = t_of(dur)
    phase = 2 * np.pi * np.cumsum(f_of_t(t)) / SR
    return np.sin(phase) + bright * np.sin(3 * phase) / 3 + bright * np.sin(5 * phase) / 5


def rising_alert():
    # A slow siren that rises and falls.
    dur = 10.0
    period = 5.0
    f = lambda t: 450 + 650 * (0.5 - 0.5 * np.cos(2 * np.pi * t / period))
    return sweep(f, dur, 0.5)


def siren():
    # Two notes, high and low.
    dur = 3.6
    # Glide 20 ms between the notes so the change doesn't click.
    def f(t):
        p = t % 1.2
        up = np.clip(p / 0.02, 0, 1)
        down = np.clip((p - 0.6) / 0.02, 0, 1)
        return 770.0 + 190.0 * (up - down)
    x = sweep(f, dur, 0.4)
    return x


def wailing_siren():
    dur = 29.0
    period = 1.6
    f = lambda t: 600 + 700 * (0.5 - 0.5 * np.cos(2 * np.pi * t / period))
    return sweep(f, dur, 0.4) * ramp(dur, 0.6, 1.0, 8)


def church_bell():
    # A tolling bell with the classic church-bell overtones.
    dur = 28.0
    buf = np.zeros(int(dur * SR))
    parts = [(0.5, 0.6, 1.6), (1.0, 1.0, 1.0), (1.2, 0.55, 0.7), (1.5, 0.35, 0.6),
             (2.0, 0.45, 0.5), (2.5, 0.18, 0.35), (3.0, 0.15, 0.3), (4.0, 0.08, 0.2)]
    strike = bell(440.0, 6.0, parts, 1.8)
    strike2 = bell(392.0, 6.0, parts, 1.8)
    t = 0.0
    k = 0
    while t < dur - 3.0:
        place(buf, strike if k % 2 == 0 else strike2, t)
        t += 2.2
        k += 1
    return buf


TONES = {
    "tone_digital": digital,
    "tone_classic_beep": classic_beep,
    "tone_alarm_clock": alarm_clock,
    "tone_loud_clock": loud_clock,
    "tone_morning_bells": morning_bells,
    "tone_gentle_rise": gentle_rise,
    "tone_rising_alert": rising_alert,
    "tone_siren": siren,
    "tone_wailing_siren": wailing_siren,
    "tone_church_bell": church_bell,
}

if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for name, fn in TONES.items():
        x = finish(fn())
        wavfile.write(os.path.join(out, name + ".wav"), SR, (x * 32767).astype(np.int16))
        print(name, round(len(x) / SR, 2), "s")
