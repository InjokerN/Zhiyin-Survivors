#!/usr/bin/env python3
"""
Studio-grade original DSP synthesizer for 只因幸存者 (Zhiyin Survivor).
Generates:
  - 4 seamlessly-looping stereo BGM tracks (44.1 kHz OGG Vorbis via ffmpeg)
  - 23 rich, multi-layered SFX clips (44.1 kHz 16-bit PCM WAV)
100% original mathematical synthesis, zero external samples.
"""

import math
import os
import subprocess
import wave
import numpy as np

SR = 44100
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")
FFMPEG = r"F:\SOFTWARE\ffmpeg-master-latest-win64-gpl-shared\bin\ffmpeg.exe"
if not os.path.exists(FFMPEG):
    FFMPEG = "ffmpeg"

RNG = np.random.default_rng(20261230)


# =============================================================================
# Core DSP Primitives
# =============================================================================

def midi_to_hz(m: float) -> float:
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def biquad_filter(x: np.ndarray, kind: str, fc: float, q: float = 0.707, gain_db: float = 0.0) -> np.ndarray:
    """Fast vectorized-safe biquad filter (LPF/HPF/BPF/PEAK) in pure numpy/python-friendly chunks or FFT."""
    # For static cutoff filters, FFT frequency-domain transfer function is exact, zero-ripple,
    # supports seamless circular convolution for loops, and runs 100x faster than sample loops in Python!
    n = x.shape[0]
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    w = 2.0 * np.pi * freqs / SR
    # Bilinear biquad exact frequency response H(e^jw)
    w0 = 2.0 * np.pi * np.clip(fc, 10.0, SR * 0.48) / SR
    cos_w0 = math.cos(w0)
    sin_w0 = math.sin(w0)
    alpha = sin_w0 / (2.0 * max(q, 0.05))
    A = 10.0 ** (gain_db / 40.0)

    if kind == "lpf":
        b0 = (1.0 - cos_w0) * 0.5
        b1 = 1.0 - cos_w0
        b2 = (1.0 - cos_w0) * 0.5
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha
    elif kind == "hpf":
        b0 = (1.0 + cos_w0) * 0.5
        b1 = -(1.0 + cos_w0)
        b2 = (1.0 + cos_w0) * 0.5
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha
    elif kind == "bpf":
        b0 = alpha
        b1 = 0.0
        b2 = -alpha
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha
    elif kind == "peak":
        b0 = 1.0 + alpha * A
        b1 = -2.0 * cos_w0
        b2 = 1.0 - alpha * A
        a0 = 1.0 + alpha / A
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha / A
    else:
        return x

    z1 = np.exp(-1j * w)
    z2 = z1 * z1
    H = (b0 + b1 * z1 + b2 * z2) / (a0 + a1 * z1 + a2 * z2)

    if x.ndim == 2:
        out = np.empty_like(x)
        for ch in range(x.shape[1]):
            out[:, ch] = np.fft.irfft(np.fft.rfft(x[:, ch]) * H, n=n)
        return out
    return np.fft.irfft(np.fft.rfft(x) * H, n=n)


def soft_clip(x: np.ndarray, drive: float = 1.2) -> np.ndarray:
    return np.tanh(x * drive) / math.tanh(drive)


def pan_stereo(mono: np.ndarray, pan: float = 0.0) -> np.ndarray:
    """Equal-power pan in [-1, 1]."""
    angle = (np.clip(pan, -1.0, 1.0) + 1.0) * 0.25 * math.pi
    return np.column_stack([mono * math.cos(angle), mono * math.sin(angle)])


def add_circular(buf: np.ndarray, start: int, clip: np.ndarray) -> None:
    """Add stereo clip into stereo loop buffer with seamless wrap-around."""
    n = buf.shape[0]
    m = clip.shape[0]
    s = start % n
    end = s + m
    if end <= n:
        buf[s:end] += clip
    else:
        first = n - s
        buf[s:n] += clip[:first]
        rem = m - first
        if rem <= n:
            buf[:rem] += clip[first:]
        else:
            # Extremely long clip: wrap chunk by chunk
            idx = first
            while idx < m:
                chunk = min(n, m - idx)
                buf[:chunk] += clip[idx:idx + chunk]
                idx += chunk


def add_linear(buf: np.ndarray, start: int, clip: np.ndarray) -> None:
    """Add clip linearly into buffer without wrapping."""
    n = buf.shape[0]
    if start >= n:
        return
    m = min(clip.shape[0], n - start)
    if m > 0:
        buf[start:start + m] += clip[:m]


def circular_reverb(stereo: np.ndarray, wet: float = 0.16, rt60: float = 0.75) -> np.ndarray:
    """Lush circular stereo feedback-delay / Schroeder-style algorithmic reverb for seamless loops."""
    n = stereo.shape[0]
    # Build a smooth, exponentially decaying diffuse stereo impulse response
    ir_len = min(n, int(SR * min(rt60 * 1.4, 1.8)))
    t = np.arange(ir_len, dtype=np.float64) / SR
    decay = np.exp(-6.9 * t / max(rt60, 0.1))
    # Early reflections + smooth diffuse tail
    ir_l = RNG.standard_normal(ir_len) * decay
    ir_r = RNG.standard_normal(ir_len) * decay
    # Pre-delay 14ms so transients stay crystal clear
    predelay = int(0.014 * SR)
    ir_l[:predelay] = 0.0
    ir_r[:predelay] = 0.0
    # Add discrete early taps
    for ms, g_l, g_r in [(18, 0.55, 0.30), (29, 0.28, 0.52), (43, 0.38, 0.25), (61, 0.22, 0.36)]:
        idx = int(ms * 0.001 * SR)
        if idx < ir_len:
            ir_l[idx] += g_l
            ir_r[idx] += g_r
    # Band-limit the reverb tail for warmth (no fizzy highs or muddy lows)
    ir = np.column_stack([ir_l, ir_r])
    ir = biquad_filter(ir, "lpf", 4200.0, 0.7)
    ir = biquad_filter(ir, "hpf", 220.0, 0.7)
    # Normalize IR energy
    norm = np.sqrt(np.mean(ir ** 2) * ir_len) + 1e-9
    ir /= norm

    # Circular convolution via FFT (exact wrap-around!)
    ir_padded = np.zeros((n, 2), dtype=np.float64)
    ir_padded[:ir_len] = ir
    wet_sig = np.empty_like(stereo)
    for ch in range(2):
        wet_sig[:, ch] = np.fft.irfft(np.fft.rfft(stereo[:, ch]) * np.fft.rfft(ir_padded[:, ch]), n=n)
    return stereo + wet * wet_sig


def circular_pingpong_delay(stereo: np.ndarray, delay_sec: float, feedback: float = 0.26, wet: float = 0.14) -> np.ndarray:
    """Seamless circular ping-pong delay filtered for warmth."""
    n = stereo.shape[0]
    d = max(1, int(round(delay_sec * SR)))
    src = biquad_filter(biquad_filter(stereo, "lpf", 3200.0, 0.7), "hpf", 280.0, 0.7)
    acc = np.zeros_like(stereo)
    cur_l = src[:, 0].copy()
    cur_r = src[:, 1].copy()
    gain = feedback
    for tap in range(1, 6):
        shift = (d * tap) % n
        if tap % 2 == 1:
            acc[:, 0] += np.roll(cur_r, shift) * gain
            acc[:, 1] += np.roll(cur_l, shift) * gain
        else:
            acc[:, 0] += np.roll(cur_l, shift) * gain
            acc[:, 1] += np.roll(cur_r, shift) * gain
        gain *= feedback
    return stereo + wet * acc


def write_wav_pcm16(path: str, audio: np.ndarray) -> None:
    clipped = np.clip(audio, -1.0, 1.0)
    pcm = np.round(clipped * 32767.0).astype(np.int16)
    channels = 1 if pcm.ndim == 1 else pcm.shape[1]
    with wave.open(path, "wb") as wf:
        wf.setnchannels(channels)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())


def write_ogg_vorbis(path: str, stereo: np.ndarray, quality: float = 6.0) -> None:
    tmp_wav = path + ".tmp.wav"
    write_wav_pcm16(tmp_wav, stereo)
    try:
        cmd = [
            FFMPEG, "-y", "-loglevel", "error",
            "-i", tmp_wav,
            "-c:a", "libvorbis", "-q:a", str(quality),
            path,
        ]
        subprocess.run(cmd, check=True)
    finally:
        if os.path.exists(tmp_wav):
            os.remove(tmp_wav)


def master_audio(audio: np.ndarray, target_rms_db: float = -14.0, peak_limit: float = 0.92, drive: float = 1.15) -> np.ndarray:
    """High-pass sub-rumble, loudness-match, soft-limit, and ensure zero DC offset."""
    x = audio - np.mean(audio, axis=0, keepdims=True)
    x = biquad_filter(x, "hpf", 28.0, 0.707)
    rms = math.sqrt(float(np.mean(x ** 2)) + 1e-12)
    target_rms = 10.0 ** (target_rms_db / 20.0)
    x = x * (target_rms / rms)
    x = soft_clip(x, drive=drive)
    peak = float(np.max(np.abs(x)) + 1e-12)
    if peak > peak_limit:
        x = x * (peak_limit / peak)
    return x


# =============================================================================
# Musical Instrument Synthesizers (for BGM)
# =============================================================================

def synth_kick(vel: float = 1.0, punch: float = 1.0, tone: float = 50.0) -> np.ndarray:
    n = int(0.32 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f = tone + (155.0 * punch) * np.exp(-t * 36.0)
    phase = 2.0 * np.pi * np.cumsum(f) / SR
    body = np.sin(phase) * np.exp(-t * 10.5)
    # Tight beater click
    click = biquad_filter(RNG.standard_normal(n), "bpf", 2600.0, 1.5) * np.exp(-t * 190.0) * 0.28 * punch
    attack = np.minimum(1.0, t / 0.002)
    out = soft_clip((body + click) * attack, 1.35) * vel * 0.85
    return out


def synth_snare(vel: float = 1.0, tight: float = 1.0, bright: float = 1.0) -> np.ndarray:
    n = int(0.24 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f = 148.0 + 95.0 * np.exp(-t * 48.0)
    phase = 2.0 * np.pi * np.cumsum(f) / SR
    body = np.sin(phase) * np.exp(-t * (18.0 * tight)) * 0.55
    noise = RNG.standard_normal(n)
    wires = biquad_filter(noise, "bpf", 2600.0 * bright, 0.75) * np.exp(-t * (16.0 * tight)) * 0.72
    snap = biquad_filter(noise, "hpf", 4200.0, 0.8) * np.exp(-t * 70.0) * 0.35
    attack = np.minimum(1.0, t / 0.0015)
    return soft_clip((body + wires + snap) * attack, 1.25) * vel * 0.72


def synth_clap(vel: float = 1.0) -> np.ndarray:
    n = int(0.22 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    noise = biquad_filter(RNG.standard_normal(n), "bpf", 1650.0, 1.1)
    env = np.zeros(n, dtype=np.float64)
    for ms, g in [(0.0, 0.85), (10.0, 0.78), (21.0, 0.92), (32.0, 1.0)]:
        idx = int(ms * 0.001 * SR)
        tt = np.maximum(0.0, t - ms * 0.001)
        mask = t >= ms * 0.001
        decay = 16.0 if ms == 32.0 else 95.0
        env += mask * g * np.exp(-tt * decay)
    return soft_clip(noise * env, 1.2) * vel * 0.58


def synth_hat(vel: float = 1.0, open_hat: bool = False) -> np.ndarray:
    dur = 0.24 if open_hat else 0.055
    n = int(dur * SR)
    t = np.arange(n, dtype=np.float64) / SR
    # Classic 808 6-oscillator metallic sheen + crisp air noise
    metal = np.zeros(n, dtype=np.float64)
    for freq in [325.0, 487.0, 612.0, 818.0, 1140.0, 1590.0]:
        metal += np.sign(np.sin(2.0 * np.pi * freq * t))
    metal = biquad_filter(metal / 6.0, "hpf", 6200.0, 0.9)
    air = biquad_filter(RNG.standard_normal(n), "hpf", 7500.0, 0.8)
    env = np.minimum(1.0, t / 0.0015) * np.exp(-t * (12.0 if open_hat else 68.0))
    return (metal * 0.45 + air * 0.55) * env * vel * 0.34


def synth_rim(vel: float = 1.0) -> np.ndarray:
    n = int(0.06 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    sig = (np.sin(2.0 * np.pi * 1680.0 * t) * 0.6 + np.sin(2.0 * np.pi * 490.0 * t) * 0.4)
    click = biquad_filter(RNG.standard_normal(n), "bpf", 2900.0, 1.8) * 0.45
    env = np.minimum(1.0, t / 0.001) * np.exp(-t * 90.0)
    return (sig + click) * env * vel * 0.45


def synth_tom(midi: float, vel: float = 1.0) -> np.ndarray:
    n = int(0.24 * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f0 = midi_to_hz(midi)
    f = f0 * (1.0 + 0.55 * np.exp(-t * 28.0))
    phase = 2.0 * np.pi * np.cumsum(f) / SR
    body = np.sin(phase) + 0.18 * np.sin(2.0 * phase)
    env = np.minimum(1.0, t / 0.002) * np.exp(-t * 14.0)
    return soft_clip(body * env, 1.2) * vel * 0.62


def synth_rhodes_note(midi: float, dur: float, vel: float = 0.8) -> np.ndarray:
    """Warm Fender Rhodes electric piano: FM bell tine + velvety sine body + gentle tremolo."""
    total = dur + 0.35
    n = int(total * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f = midi_to_hz(midi)
    # Tine FM bell transient
    tine_env = np.exp(-t * 11.0)
    mod = np.sin(2.0 * np.pi * f * 7.0 * t) * tine_env * 0.45 * vel
    body = np.sin(2.0 * np.pi * f * t + mod)
    warmth = 0.28 * np.sin(2.0 * np.pi * f * 2.0 * t) * np.exp(-t * 4.5)
    warmth += 0.10 * np.sin(2.0 * np.pi * f * 3.0 * t) * np.exp(-t * 8.0)
    # Smooth attack + sustain + release
    att = np.minimum(1.0, t / 0.007)
    rel = np.where(t < dur, np.exp(-t * 1.4), np.exp(-dur * 1.4) * np.exp(-(t - dur) * 14.0))
    trem = 1.0 + 0.07 * np.sin(2.0 * np.pi * 4.8 * t)
    sig = (body + warmth) * att * rel * trem * vel * 0.28
    return sig


def synth_funk_bass(midi: float, dur: float, vel: float = 0.9, gritty: float = 0.5) -> np.ndarray:
    """Punchy funk / synth bass with tight harmonic pluck and clean sub weight."""
    total = dur + 0.08
    n = int(total * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f = midi_to_hz(midi)
    # Slight pitch-in slide for groove
    f_curve = f * (1.0 - 0.03 * np.exp(-t * 95.0))
    ph = 2.0 * np.pi * np.cumsum(f_curve) / SR
    # Additive bandlimited rich bass (sub + punchy low harmonics)
    sub = np.sin(ph) * 0.68
    pluck_env = np.exp(-t * 11.0)
    harm = (
        0.42 * np.sin(2.0 * ph) * (0.45 + 0.55 * pluck_env)
        + 0.24 * gritty * np.sin(3.0 * ph) * (0.25 + 0.75 * pluck_env)
        + 0.16 * gritty * np.sin(4.0 * ph) * pluck_env
        + 0.10 * gritty * np.sin(5.0 * ph) * np.exp(-t * 18.0)
        + 0.07 * gritty * np.sin(6.0 * ph) * np.exp(-t * 24.0)
    )
    att = np.minimum(1.0, t / 0.004)
    rel = np.where(t < dur, 1.0, np.exp(-(t - dur) * 32.0))
    sig = soft_clip((sub + harm) * att * rel, 1.3) * vel * 0.48
    return sig


def synth_brass_stab(midis: list, dur: float, vel: float = 0.8, bright: float = 1.0) -> np.ndarray:
    """Detuned warm brass / funk synth chord stab."""
    total = dur + 0.18
    n = int(total * SR)
    t = np.arange(n, dtype=np.float64) / SR
    acc = np.zeros(n, dtype=np.float64)
    for m in midis:
        f = midi_to_hz(m)
        for det in (-0.0035, 0.0, 0.0038):
            fd = f * (1.0 + det)
            # Bandlimited warm saw (harmonics 1..7)
            s = np.zeros(n, dtype=np.float64)
            for k in range(1, 8):
                if fd * k < SR * 0.42:
                    s += ((-1.0) ** (k + 1)) * np.sin(2.0 * np.pi * fd * k * t) / k
            acc += s / 3.0
    acc /= max(1, len(midis))
    # Bright brass bloom envelope
    att = np.minimum(1.0, t / 0.016)
    rel = np.where(t < dur, 0.72 + 0.28 * np.exp(-t * 6.0), 0.72 * np.exp(-(t - dur) * 16.0))
    sig = biquad_filter(acc * att * rel, "lpf", 2400.0 * bright, 0.85)
    return soft_clip(sig, 1.15) * vel * 0.34


def synth_lead_note(midi: float, dur: float, vel: float = 0.85, style: str = "arcade") -> np.ndarray:
    """Expressive melodic lead with vibrato, subtle pitch scoop, and rich harmonics."""
    total = dur + 0.14
    n = int(total * SR)
    t = np.arange(n, dtype=np.float64) / SR
    f0 = midi_to_hz(midi)
    vib_depth = 0.0055 * np.minimum(1.0, t / 0.18)
    vib = 1.0 + vib_depth * np.sin(2.0 * np.pi * 5.6 * t)
    scoop = 1.0 - 0.018 * np.exp(-t * 55.0)
    ph = 2.0 * np.pi * np.cumsum(f0 * vib * scoop) / SR

    if style == "bell":
        # Sunny playful bell-brass lead for Title screen
        sig = (
            0.65 * np.sin(ph)
            + 0.32 * np.sin(2.0 * ph) * (0.4 + 0.6 * np.exp(-t * 8.0))
            + 0.18 * np.sin(3.0 * ph) * np.exp(-t * 10.0)
            + 0.12 * np.sin(4.0 * ph) * np.exp(-t * 16.0)
        )
        att = np.minimum(1.0, t / 0.005)
        rel = np.where(t < dur, 0.65 + 0.35 * np.exp(-t * 5.0), 0.65 * np.exp(-(t - dur) * 18.0))
        return sig * att * rel * vel * 0.28
    elif style == "flute":
        # Cozy backstage breathy whistle/synth lead for Locker Room
        sig = 0.78 * np.sin(ph) + 0.16 * np.sin(2.0 * ph) + 0.05 * np.sin(3.0 * ph)
        breath = biquad_filter(RNG.standard_normal(n), "bpf", f0 * 2.0, 2.5) * 0.08 * np.exp(-t * 18.0)
        att = np.minimum(1.0, t / 0.025)
        rel = np.where(t < dur, 1.0, np.exp(-(t - dur) * 14.0))
        return (sig + breath) * att * rel * vel * 0.24
    elif style == "boss":
        # Fierce detuned synth-rock lead for Boss fight
        ph2 = 2.0 * np.pi * np.cumsum(f0 * 1.0045 * vib * scoop) / SR
        s1 = np.zeros(n, dtype=np.float64)
        for k in range(1, 9):
            if f0 * k < SR * 0.4:
                s1 += (np.sin(k * ph) + np.sin(k * ph2)) * (0.5 / k)
        att = np.minimum(1.0, t / 0.008)
        rel = np.where(t < dur, 0.85 + 0.15 * np.exp(-t * 7.0), 0.85 * np.exp(-(t - dur) * 20.0))
        sig = biquad_filter(s1 * att * rel, "lpf", 4400.0, 1.1)
        return soft_clip(sig, 1.45) * vel * 0.26
    else:
        # Punchy, glossy electro-funk arcade lead for Battle
        ph2 = 2.0 * np.pi * np.cumsum(f0 * 1.003 * vib * scoop) / SR
        # Square-ish odd harmonics + warm 2nd harmonic
        sig = (
            0.55 * (np.sin(ph) + np.sin(ph2)) * 0.5
            + 0.26 * np.sin(2.0 * ph) * (0.5 + 0.5 * np.exp(-t * 7.0))
            + 0.20 * np.sin(3.0 * ph) * (0.4 + 0.6 * np.exp(-t * 9.0))
            + 0.10 * np.sin(5.0 * ph) * np.exp(-t * 14.0)
        )
        att = np.minimum(1.0, t / 0.006)
        rel = np.where(t < dur, 0.80 + 0.20 * np.exp(-t * 6.0), 0.80 * np.exp(-(t - dur) * 20.0))
        return soft_clip(sig * att * rel, 1.2) * vel * 0.28


def synth_clav_pluck(midis: list, dur: float = 0.11, vel: float = 0.7) -> np.ndarray:
    """Funky muted clavinet / guitar chop."""
    total = dur + 0.05
    n = int(total * SR)
    t = np.arange(n, dtype=np.float64) / SR
    acc = np.zeros(n, dtype=np.float64)
    for m in midis:
        f = midi_to_hz(m)
        for k in range(1, 7):
            acc += np.sin(2.0 * np.pi * f * k * t) * (1.0 / (k ** 0.85))
    acc /= max(1, len(midis))
    env = np.minimum(1.0, t / 0.002) * np.exp(-t * (1.0 / max(dur, 0.04)) * 2.2)
    sig = biquad_filter(acc * env, "bpf", 1800.0, 0.85)
    return sig * vel * 0.30


# =============================================================================
# BGM Track Generators (4 Original Seamless Loops)
# =============================================================================

def generate_bgm_title() -> np.ndarray:
    """Title BGM: Sunny, upbeat Funk-Pop Arcade Groove in F Major (114 BPM, 16 bars, ~33.7s)."""
    bpm = 114.0
    step = 60.0 / bpm / 4.0  # 16th note
    bars = 16
    total_steps = bars * 16
    n = int(round(total_steps * step * SR))
    buf = np.zeros((n, 2), dtype=np.float64)
    mel_bus = np.zeros((n, 2), dtype=np.float64)

    # Chord progression: 1 chord per bar (F major sunny city-pop funk)
    chords = [
        # Section A (bars 0..7)
        ([58, 62, 65, 69], 46),  # BbMaj7
        ([60, 64, 67, 70, 74], 48),  # C9
        ([57, 60, 64, 67], 45),  # Am7
        ([62, 65, 69, 72], 50),  # Dm7
        ([58, 62, 65, 69], 46),  # BbMaj7
        ([60, 64, 67, 70, 74], 48),  # C9
        ([53, 57, 60, 64], 41),  # FMaj7
        ([53, 57, 60, 63], 45),  # F7/A
        # Section B (bars 8..15)
        ([55, 58, 62, 65], 43),  # Gm7
        ([60, 64, 67, 70], 48),  # C7
        ([57, 60, 64, 67], 45),  # Am7
        ([62, 65, 69, 72], 50),  # Dm7
        ([58, 62, 65, 69], 46),  # BbMaj7
        ([59, 62, 65, 68], 47),  # Bdim7
        ([60, 65, 67, 70], 48),  # C9sus4
        ([60, 64, 67, 70], 48),  # C7
    ]

    kick_hit = synth_kick(0.95, punch=0.9, tone=52.0)
    snare_hit = synth_snare(0.75, tight=1.15, bright=1.05)
    clap_hit = synth_clap(0.62)
    hat_c = synth_hat(0.62, False)
    hat_o = synth_hat(0.58, True)
    rim_hit = synth_rim(0.42)

    for b in range(bars):
        chord, bass_root = chords[b]
        bar_s = b * 16

        # Drums: bouncy pop-funk pattern
        for s in range(16):
            pos = int(round((bar_s + s) * step * SR))
            if s in (0, 6, 10) or (b % 2 == 1 and s == 14):
                add_circular(buf, pos, pan_stereo(kick_hit * (1.0 if s == 0 else 0.82), 0.0))
            if s in (4, 12):
                add_circular(buf, pos, pan_stereo(snare_hit, 0.04))
                add_circular(buf, pos, pan_stereo(clap_hit * 0.7, -0.10))
            if s in (3, 11) and b % 2 == 0:
                add_circular(buf, pos, pan_stereo(rim_hit, 0.25))
            if s % 2 == 0:
                vel = 0.85 if s % 4 == 0 else 0.55
                add_circular(buf, pos, pan_stereo(hat_c * vel, 0.22))
            elif s == 14 and b % 4 == 3:
                add_circular(buf, pos, pan_stereo(hat_o * 0.7, 0.24))

        # Turnaround tom fill on bar 7 and bar 15
        if b in (7, 15):
            for idx, (s, tm) in enumerate([(11, 57), (13, 53), (14, 50), (15, 48)]):
                pos = int(round((bar_s + s) * step * SR))
                add_circular(buf, pos, pan_stereo(synth_tom(tm, 0.72), -0.3 + idx * 0.2))

        # Rhodes chords: syncopated sunny comping
        for s, d_steps, v in [(0, 6, 0.82), (6, 4, 0.65), (10, 5, 0.74)]:
            pos = int(round((bar_s + s) * step * SR))
            for idx, m in enumerate(chord):
                note = synth_rhodes_note(m, d_steps * step, v)
                add_circular(mel_bus, pos + idx * 140, pan_stereo(note, -0.32 + 0.16 * idx))

        # Funky clav chops on offbeats
        for s in (3, 8, 14):
            pos = int(round((bar_s + s) * step * SR))
            chop = synth_clav_pluck([m + 12 for m in chord[:3]], 0.09, 0.52)
            add_circular(mel_bus, pos, pan_stereo(chop, 0.38))

        # Bouncy slap bassline
        bass_pat = [
            (0, bass_root, 3, 0.95),
            (4, bass_root + 12, 2, 0.75),
            (6, bass_root, 2, 0.85),
            (8, bass_root + 7, 2, 0.78),
            (10, bass_root, 3, 0.90),
            (14, bass_root + (5 if b % 2 == 0 else 7), 2, 0.78),
        ]
        for s, bm, d_s, bv in bass_pat:
            pos = int(round((bar_s + s) * step * SR))
            add_circular(buf, pos, pan_stereo(synth_funk_bass(bm, d_s * step * 0.92, bv, 0.55), -0.05))

    # Catchy sunny lead melody (16 bars, A + B phrases)
    melody = [
        # Bar 0 (BbMaj7)
        (0, 77, 3), (3, 74, 2), (6, 72, 2), (8, 74, 4), (12, 77, 3),
        # Bar 1 (C9)
        (16, 79, 3), (19, 77, 2), (22, 76, 2), (24, 72, 6),
        # Bar 2 (Am7)
        (32, 76, 3), (35, 74, 2), (38, 72, 2), (40, 69, 4), (44, 72, 3),
        # Bar 3 (Dm7)
        (48, 74, 6), (56, 72, 2), (58, 74, 2), (60, 77, 3),
        # Bar 4 (BbMaj7)
        (64, 81, 3), (67, 79, 2), (70, 77, 2), (72, 74, 4), (76, 77, 3),
        # Bar 5 (C9)
        (80, 79, 4), (84, 81, 2), (86, 79, 2), (88, 76, 6),
        # Bar 6 (FMaj7)
        (96, 77, 6), (104, 76, 2), (106, 74, 2), (108, 72, 3),
        # Bar 7 (F7/A)
        (112, 77, 4), (118, 79, 2), (120, 81, 4),
        # Section B: Bar 8 (Gm7)
        (128, 82, 3), (131, 81, 2), (134, 79, 2), (136, 77, 4), (140, 79, 3),
        # Bar 9 (C7)
        (144, 76, 3), (147, 79, 2), (150, 76, 2), (152, 72, 6),
        # Bar 10 (Am7)
        (160, 81, 3), (163, 79, 2), (166, 76, 2), (168, 79, 4), (172, 76, 3),
        # Bar 11 (Dm7)
        (176, 74, 6), (184, 77, 2), (186, 79, 2), (188, 81, 3),
        # Bar 12 (BbMaj7)
        (192, 82, 3), (195, 81, 2), (198, 79, 2), (200, 77, 4), (204, 74, 3),
        # Bar 13 (Bdim7)
        (208, 77, 3), (211, 80, 3), (214, 77, 2), (216, 74, 6),
        # Bar 14 (C9sus4)
        (224, 77, 4), (228, 79, 4), (232, 81, 4), (236, 79, 3),
        # Bar 15 (C7)
        (240, 76, 4), (244, 74, 2), (246, 72, 2), (248, 74, 3), (252, 76, 3),
    ]
    for s, m, d_s in melody:
        pos = int(round(s * step * SR))
        note = synth_lead_note(m, d_s * step * 0.90, 0.88, style="bell")
        add_circular(mel_bus, pos, pan_stereo(note, -0.14))

    mel_bus = circular_pingpong_delay(mel_bus, step * 3.0, feedback=0.22, wet=0.14)
    mix = buf + mel_bus
    mix = circular_reverb(mix, wet=0.15, rt60=0.72)
    return master_audio(mix, target_rms_db=-15.5, peak_limit=0.90, drive=1.12)


def generate_bgm_locker() -> np.ndarray:
    """Locker Room BGM: Stylish Backstage Lo-Fi Funk / Hip-Hop Beat in D Dorian (96 BPM, 16 bars, ~40s)."""
    bpm = 96.0
    step = 60.0 / bpm / 4.0
    bars = 16
    total_steps = bars * 16
    n = int(round(total_steps * step * SR))
    buf = np.zeros((n, 2), dtype=np.float64)
    mel_bus = np.zeros((n, 2), dtype=np.float64)

    # Cozy jazzy progression
    chords = [
        ([62, 65, 69, 72, 76], 50),  # Dm9
        ([55, 59, 62, 65, 69], 43),  # G9/13
        ([62, 65, 69, 72, 76], 50),  # Dm9
        ([57, 61, 64, 67, 72], 45),  # A7#9
        ([62, 65, 69, 72, 76], 50),  # Dm9
        ([55, 59, 62, 65, 69], 43),  # G9
        ([58, 62, 65, 69], 46),      # BbMaj7
        ([57, 61, 64, 67], 45),      # A7
        # Section B
        ([58, 62, 65, 69], 46),      # BbMaj7
        ([57, 60, 64, 67], 45),      # Am7
        ([55, 58, 62, 65], 43),      # Gm7
        ([60, 64, 67, 70], 48),      # C7
        ([53, 57, 60, 64], 41),      # FMaj7
        ([58, 62, 65, 69], 46),      # BbMaj7
        ([52, 55, 58, 62], 40),      # Em7b5
        ([57, 61, 64, 67], 45),      # A7
    ]

    kick_hit = synth_kick(0.90, punch=0.72, tone=47.0)
    snare_hit = synth_snare(0.65, tight=1.25, bright=0.88)
    rim_hit = synth_rim(0.55)
    hat_c = synth_hat(0.46, False)
    hat_o = synth_hat(0.44, True)

    def swung_pos(bar_idx: int, s: int) -> int:
        # Subtle hip-hop swing on odd 16th notes
        swing = 0.14 * step if (s % 2 == 1) else 0.0
        return int(round(((bar_idx * 16 + s) * step + swing) * SR))

    for b in range(bars):
        chord, root = chords[b]
        # Warm boom-bap groove
        for s in range(16):
            pos = swung_pos(b, s)
            if s in (0, 7, 10) or (b % 2 == 1 and s == 14):
                add_circular(buf, pos, pan_stereo(kick_hit * (1.0 if s == 0 else 0.78), 0.0))
            if s in (4, 12):
                add_circular(buf, pos, pan_stereo(snare_hit, -0.05))
                add_circular(buf, pos, pan_stereo(rim_hit * 0.55, 0.14))
            if s in (9, 15) and b % 2 == 0:
                add_circular(buf, pos, pan_stereo(rim_hit * 0.40, 0.28))
            if s % 2 == 0:
                v = 0.85 if s % 4 == 0 else 0.48
                add_circular(buf, pos, pan_stereo(hat_c * v, 0.24))
            elif s == 14 and b % 2 == 0:
                add_circular(buf, pos, pan_stereo(hat_o * 0.65, 0.28))

        # Lush Rhodes electric piano chords
        for s, d_s, v in [(0, 7, 0.76), (8, 6, 0.58)]:
            pos = swung_pos(b, s)
            for idx, m in enumerate(chord):
                note = synth_rhodes_note(m, d_s * step, v)
                add_circular(mel_bus, pos + idx * 180, pan_stereo(note, -0.35 + 0.16 * idx))

        # Subtle muted funk guitar / clav
        for s in (6, 11, 14):
            if (b + s) % 3 != 0:
                pos = swung_pos(b, s)
                chop = synth_clav_pluck(chord[1:4], 0.08, 0.42)
                add_circular(mel_bus, pos, pan_stereo(chop, 0.40))

        # Deep groovy pocket bass
        bass_notes = [
            (0, root, 4, 0.90),
            (6, root + 7, 2, 0.68),
            (7, root + 12, 2, 0.76),
            (10, root, 3, 0.84),
            (14, root + (5 if b % 2 == 0 else 3), 2, 0.72),
        ]
        for s, bm, d_s, bv in bass_notes:
            pos = swung_pos(b, s)
            add_circular(buf, pos, pan_stereo(synth_funk_bass(bm, d_s * step * 0.92, bv, 0.35), -0.04))

    # Laid-back playful synth-flute motif (leaves space so it feels chill & stylish)
    motif = [
        # Bars 0..3
        (2, 74, 3), (6, 77, 2), (8, 79, 4), (12, 77, 3),
        (20, 76, 3), (24, 74, 4), (28, 72, 3),
        (34, 74, 3), (38, 77, 2), (40, 81, 4), (44, 79, 3),
        (52, 76, 6), (60, 73, 3),
        # Bars 4..7
        (66, 74, 3), (70, 77, 2), (72, 79, 3), (76, 81, 3),
        (82, 79, 4), (88, 77, 4), (92, 74, 3),
        (98, 77, 4), (104, 74, 4), (108, 72, 3),
        (114, 73, 6), (122, 76, 3),
        # Bars 8..15 (Section B)
        (130, 81, 4), (136, 79, 2), (138, 77, 4),
        (146, 79, 4), (152, 76, 4), (156, 74, 3),
        (162, 77, 3), (166, 74, 3), (170, 72, 4),
        (178, 76, 6), (186, 79, 3),
        (194, 81, 4), (200, 77, 4), (204, 74, 3),
        (210, 77, 3), (214, 79, 3), (218, 81, 4),
        (226, 79, 4), (232, 77, 4), (236, 76, 3),
        (242, 73, 6), (250, 76, 4),
    ]
    for s, m, d_s in motif:
        pos = swung_pos(s // 16, s % 16)
        note = synth_lead_note(m, d_s * step * 0.95, 0.78, style="flute")
        add_circular(mel_bus, pos, pan_stereo(note, -0.18))

    mel_bus = circular_pingpong_delay(mel_bus, step * 3.0, feedback=0.25, wet=0.15)
    mix = buf + mel_bus
    mix = circular_reverb(mix, wet=0.18, rt60=0.88)
    return master_audio(mix, target_rms_db=-16.0, peak_limit=0.90, drive=1.10)


def generate_bgm_battle() -> np.ndarray:
    """Battle BGM: High-Energy Electro-Funk Survivor Groove in E Minor (128 BPM, 24 bars, 45.0s)."""
    bpm = 128.0
    step = 60.0 / bpm / 4.0
    bars = 24
    total_steps = bars * 16
    n = int(round(total_steps * step * SR))
    buf = np.zeros((n, 2), dtype=np.float64)
    mel_bus = np.zeros((n, 2), dtype=np.float64)
    sidechain = np.ones(n, dtype=np.float64)

    # 24-bar A(8) + B(8) + C(8) structure
    chords = [
        # A (bars 0..7)
        ([64, 67, 71, 74], 40),  # Em7
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([62, 66, 69, 71], 38),  # D6
        ([59, 62, 66, 69], 35),  # Bm7
        ([64, 67, 71, 74], 40),  # Em7
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([57, 60, 64, 67], 33),  # Am7
        ([59, 63, 66, 69], 35),  # B7
        # B - Heroic Chorus (bars 8..15)
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([62, 66, 69, 74], 38),  # D
        ([64, 67, 71, 76], 40),  # Em7
        ([59, 62, 67, 71], 35),  # G/B
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([62, 66, 69, 74], 38),  # D
        ([63, 66, 69, 71], 39),  # B7/D#
        ([64, 67, 71, 76], 40),  # Em7
        # C - Funky Groove Bridge (bars 16..23)
        ([57, 60, 64, 67], 33),  # Am7
        ([59, 62, 66, 69], 35),  # Bm7
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([62, 66, 69, 74], 38),  # D
        ([64, 67, 71, 74], 40),  # Em7
        ([60, 64, 67, 71], 36),  # Cmaj7
        ([57, 60, 64, 67], 33),  # Am7
        ([59, 63, 66, 69], 35),  # B7
    ]

    kick_hit = synth_kick(1.0, punch=1.15, tone=49.0)
    snare_hit = synth_snare(0.86, tight=1.08, bright=1.12)
    clap_hit = synth_clap(0.68)
    hat_c = synth_hat(0.65, False)
    hat_o = synth_hat(0.66, True)

    # Precompute short sidechain dip curve (110ms)
    sc_len = int(0.11 * SR)
    sc_curve = 1.0 - 0.34 * np.exp(-np.arange(sc_len) / (0.032 * SR))

    for b in range(bars):
        chord, root = chords[b]
        bar_s = b * 16
        is_chorus = 8 <= b < 16

        # Punchy 4-on-the-floor electro-funk drums
        for s in range(16):
            pos = int(round((bar_s + s) * step * SR))
            if s % 4 == 0 or (is_chorus and s == 14):
                add_circular(buf, pos, pan_stereo(kick_hit * (1.0 if s % 4 == 0 else 0.78), 0.0))
                # Apply sidechain dip on main beats
                if s % 4 == 0:
                    end = min(n, pos + sc_len)
                    sidechain[pos:end] = np.minimum(sidechain[pos:end], sc_curve[:end - pos])
            if s in (4, 12):
                add_circular(buf, pos, pan_stereo(snare_hit, 0.03))
                add_circular(buf, pos, pan_stereo(clap_hit * (0.85 if is_chorus else 0.55), -0.08))
            if s % 2 == 0:
                if s % 4 == 2:
                    add_circular(buf, pos, pan_stereo(hat_o * (0.80 if is_chorus else 0.55), 0.24))
                else:
                    add_circular(buf, pos, pan_stereo(hat_c * 0.72, 0.20))
            elif is_chorus and s % 4 == 3:
                add_circular(buf, pos, pan_stereo(hat_c * 0.48, -0.22))

        # Energetic fills at section boundaries
        if b in (7, 15, 23):
            for idx, (s, tm) in enumerate([(10, 59), (12, 55), (13, 52), (14, 50), (15, 47)]):
                pos = int(round((bar_s + s) * step * SR))
                add_circular(buf, pos, pan_stereo(synth_tom(tm, 0.80), -0.35 + idx * 0.17))

        # Driving octave synth-funk bass (16th-note groove!)
        bass_pat = [
            (0, root, 2, 0.96), (2, root + 12, 2, 0.80),
            (4, root, 2, 0.92), (6, root + 12, 2, 0.78),
            (8, root, 2, 0.94), (10, root + 7, 2, 0.80),
            (12, root + 12, 2, 0.88), (14, root + (10 if b % 2 == 0 else 12), 2, 0.82),
        ]
        for s, bm, d_s, bv in bass_pat:
            pos = int(round((bar_s + s) * step * SR))
            add_circular(mel_bus, pos, pan_stereo(synth_funk_bass(bm, d_s * step * 0.88, bv, 0.75), 0.0))

        # Punchy brass/synth stabs
        stab_pat = [(0, 3, 0.78), (6, 2, 0.66), (10, 2, 0.68), (14, 2, 0.64)] if is_chorus else [(0, 3, 0.66), (6, 2, 0.56), (12, 2, 0.58)]
        for s, d_s, sv in stab_pat:
            pos = int(round((bar_s + s) * step * SR))
            stab = synth_brass_stab(chord, d_s * step, sv, bright=1.15 if is_chorus else 0.92)
            add_circular(mel_bus, pos, pan_stereo(stab, -0.25 if s % 4 == 0 else 0.25))

        # Funky clavinet rhythm in A and C
        if not is_chorus:
            for s in (3, 7, 11, 15):
                pos = int(round((bar_s + s) * step * SR))
                add_circular(mel_bus, pos, pan_stereo(synth_clav_pluck(chord, 0.08, 0.56), 0.36))

    # Catchy high-energy battle melody across all 24 bars
    melody = [
        # Section A (bars 0..7)
        (0, 76, 3), (3, 79, 2), (6, 76, 2), (8, 74, 2), (10, 76, 4), (14, 71, 2),
        (16, 72, 3), (19, 76, 2), (22, 74, 2), (24, 72, 4), (28, 71, 3),
        (32, 74, 3), (35, 78, 2), (38, 76, 2), (40, 74, 4), (44, 71, 3),
        (48, 71, 6), (56, 74, 2), (58, 76, 2), (60, 79, 3),
        (64, 76, 3), (67, 79, 2), (70, 81, 2), (72, 79, 4), (76, 76, 3),
        (80, 79, 3), (83, 76, 2), (86, 74, 2), (88, 72, 6),
        (96, 76, 3), (99, 74, 2), (102, 72, 2), (104, 71, 4), (108, 72, 3),
        (112, 74, 4), (116, 75, 4), (120, 78, 6),
        # Section B - Heroic Chorus (bars 8..15)
        (128, 84, 3), (131, 83, 2), (134, 79, 2), (136, 76, 4), (140, 79, 3),
        (144, 81, 3), (147, 79, 2), (150, 78, 2), (152, 74, 6),
        (160, 79, 3), (163, 76, 2), (166, 79, 2), (168, 83, 4), (172, 81, 3),
        (176, 79, 6), (184, 76, 2), (186, 79, 2), (188, 83, 3),
        (192, 84, 3), (195, 83, 2), (198, 81, 2), (200, 79, 4), (204, 76, 3),
        (208, 81, 4), (212, 83, 2), (214, 81, 2), (216, 78, 6),
        (224, 79, 3), (227, 78, 2), (230, 75, 2), (232, 71, 4), (236, 75, 3),
        (240, 76, 8), (248, 79, 4), (252, 76, 3),
        # Section C - Funky Bridge (bars 16..23)
        (256, 81, 2), (258, 79, 2), (260, 76, 2), (262, 79, 2), (264, 81, 4), (268, 76, 3),
        (272, 78, 2), (274, 76, 2), (276, 74, 2), (278, 76, 2), (280, 78, 4), (284, 74, 3),
        (288, 79, 3), (291, 76, 2), (294, 79, 2), (296, 84, 4), (300, 83, 3),
        (304, 81, 4), (308, 78, 4), (312, 74, 6),
        (320, 76, 3), (323, 79, 2), (326, 83, 2), (328, 81, 4), (332, 79, 3),
        (336, 76, 3), (339, 72, 2), (342, 76, 2), (344, 79, 6),
        (352, 81, 3), (355, 79, 2), (358, 76, 2), (360, 72, 4), (364, 76, 3),
        (368, 75, 4), (372, 78, 4), (376, 83, 6),
    ]
    for s, m, d_s in melody:
        pos = int(round(s * step * SR))
        is_b = 128 <= s < 256
        note = synth_lead_note(m, d_s * step * 0.90, 0.92 if is_b else 0.84, style="arcade")
        add_circular(mel_bus, pos, pan_stereo(note, -0.10))
        # Octave shimmer on chorus accents
        if is_b and d_s >= 3:
            hi = synth_lead_note(m + 12, d_s * step * 0.72, 0.24, style="bell")
            add_circular(mel_bus, pos, pan_stereo(hi, 0.24))

    mel_bus *= sidechain[:, None]
    mel_bus = circular_pingpong_delay(mel_bus, step * 3.0, feedback=0.22, wet=0.14)
    mix = buf + mel_bus
    mix = circular_reverb(mix, wet=0.14, rt60=0.65)
    return master_audio(mix, target_rms_db=-13.8, peak_limit=0.92, drive=1.18)


def generate_bgm_boss() -> np.ndarray:
    """Boss BGM: Intense Synth-Rock / Funk-Battle Boss Theme in C Minor (140 BPM, 24 bars, ~41.1s)."""
    bpm = 140.0
    step = 60.0 / bpm / 4.0
    bars = 24
    total_steps = bars * 16
    n = int(round(total_steps * step * SR))
    buf = np.zeros((n, 2), dtype=np.float64)
    mel_bus = np.zeros((n, 2), dtype=np.float64)
    sidechain = np.ones(n, dtype=np.float64)

    chords = [
        # A (bars 0..7)
        ([60, 63, 67, 72], 36),  # Cm
        ([56, 60, 63, 68], 32),  # Ab
        ([58, 62, 65, 70], 34),  # Bb
        ([55, 59, 62, 67], 31),  # G7
        ([60, 63, 67, 72], 36),  # Cm
        ([56, 60, 63, 68], 32),  # Ab
        ([53, 56, 60, 65], 29),  # Fm
        ([55, 59, 62, 65], 31),  # G7
        # B - Showdown (bars 8..15)
        ([53, 56, 60, 65], 29),  # Fm
        ([58, 62, 65, 70], 34),  # Bb
        ([63, 67, 70, 74], 39),  # EbMaj7
        ([56, 60, 63, 67], 32),  # AbMaj7
        ([53, 56, 60, 65], 29),  # Fm
        ([55, 59, 62, 67], 31),  # G7
        ([60, 63, 67, 72], 36),  # Cm
        ([55, 59, 62, 65], 31),  # G7
        # C - Climax Riff (bars 16..23)
        ([60, 63, 67, 72], 36),  # Cm
        ([63, 67, 70, 75], 39),  # Eb
        ([53, 56, 60, 65], 29),  # Fm
        ([55, 59, 62, 67], 31),  # G7
        ([56, 60, 63, 68], 32),  # Ab
        ([58, 62, 65, 70], 34),  # Bb
        ([60, 63, 67, 72], 36),  # Cm
        ([55, 59, 62, 65], 31),  # G7
    ]

    kick_hit = synth_kick(1.0, punch=1.25, tone=46.0)
    snare_hit = synth_snare(0.92, tight=1.0, bright=1.2)
    hat_c = synth_hat(0.68, False)
    hat_o = synth_hat(0.66, True)
    sc_len = int(0.095 * SR)
    sc_curve = 1.0 - 0.30 * np.exp(-np.arange(sc_len) / (0.028 * SR))

    for b in range(bars):
        chord, root = chords[b]
        bar_s = b * 16

        # Driving urgent drums
        for s in range(16):
            pos = int(round((bar_s + s) * step * SR))
            if s in (0, 2, 6, 8, 10, 14):
                v = 1.0 if s in (0, 8) else 0.76
                add_circular(buf, pos, pan_stereo(kick_hit * v, 0.0))
                if s in (0, 8):
                    end = min(n, pos + sc_len)
                    sidechain[pos:end] = np.minimum(sidechain[pos:end], sc_curve[:end - pos])
            if s in (4, 12):
                add_circular(buf, pos, pan_stereo(snare_hit, 0.02))
            if s % 2 == 0:
                add_circular(buf, pos, pan_stereo((hat_o if s in (6, 14) else hat_c) * 0.76, 0.22))
            else:
                add_circular(buf, pos, pan_stereo(hat_c * 0.45, -0.20))

        if b in (7, 15, 23):
            for idx, (s, tm) in enumerate([(8, 60), (10, 56), (11, 55), (12, 53), (13, 51), (14, 48), (15, 43)]):
                pos = int(round((bar_s + s) * step * SR))
                add_circular(buf, pos, pan_stereo(synth_tom(tm, 0.85), -0.4 + idx * 0.13))

        # Galloping 16th-note boss bass
        for s in range(0, 16, 2):
            pos = int(round((bar_s + s) * step * SR))
            bm = root + (12 if s % 4 == 2 else 0)
            add_circular(mel_bus, pos, pan_stereo(synth_funk_bass(bm, step * 1.75, 0.92, 0.95), 0.0))

        # Dramatic brass stabs
        for s, d_s in [(0, 3), (3, 2), (6, 2), (10, 3), (14, 2)]:
            pos = int(round((bar_s + s) * step * SR))
            stab = synth_brass_stab(chord, d_s * step, 0.74, bright=1.25)
            add_circular(mel_bus, pos, pan_stereo(stab, -0.30 if s < 8 else 0.30))

        # Urgent 16th arpeggio in B & C
        if b >= 8:
            for s in range(16):
                pos = int(round((bar_s + s) * step * SR))
                arp_m = chord[s % len(chord)] + 12
                add_circular(mel_bus, pos, pan_stereo(synth_clav_pluck([arp_m], 0.06, 0.42), 0.38 if s % 2 == 0 else -0.38))

    # Fierce heroic Boss lead melody
    melody = [
        # A
        (0, 72, 3), (3, 75, 2), (6, 79, 2), (8, 77, 2), (10, 75, 2), (12, 74, 3),
        (16, 75, 3), (19, 72, 2), (22, 68, 2), (24, 72, 6),
        (32, 74, 3), (35, 77, 2), (38, 75, 2), (40, 74, 2), (42, 72, 2), (44, 70, 3),
        (48, 71, 6), (56, 74, 2), (58, 77, 2), (60, 79, 3),
        (64, 84, 3), (67, 82, 2), (70, 79, 2), (72, 75, 4), (76, 79, 3),
        (80, 80, 3), (83, 79, 2), (86, 75, 2), (88, 72, 6),
        (96, 77, 3), (99, 75, 2), (102, 74, 2), (104, 72, 4), (108, 74, 3),
        (112, 79, 6), (120, 77, 2), (122, 74, 2), (124, 71, 3),
        # B
        (128, 80, 4), (132, 79, 2), (134, 77, 2), (136, 75, 4), (140, 77, 3),
        (144, 82, 4), (148, 80, 2), (150, 79, 2), (152, 77, 6),
        (160, 82, 3), (163, 79, 2), (166, 75, 2), (168, 79, 4), (172, 82, 3),
        (176, 84, 6), (184, 82, 2), (186, 80, 2), (188, 79, 3),
        (192, 80, 3), (195, 77, 2), (198, 75, 2), (200, 77, 4), (204, 80, 3),
        (208, 79, 4), (212, 77, 2), (214, 74, 2), (216, 71, 6),
        (224, 72, 3), (227, 75, 2), (230, 79, 2), (232, 84, 6),
        (240, 83, 6), (248, 79, 4), (252, 74, 3),
        # C - Climax
        (256, 84, 2), (258, 82, 2), (260, 79, 2), (262, 82, 2), (264, 84, 4), (268, 79, 3),
        (272, 82, 2), (274, 79, 2), (276, 75, 2), (278, 79, 2), (280, 82, 4), (284, 79, 3),
        (288, 80, 3), (291, 77, 2), (294, 80, 2), (296, 84, 4), (300, 82, 3),
        (304, 83, 4), (308, 79, 4), (312, 74, 6),
        (320, 80, 3), (323, 82, 2), (326, 84, 2), (328, 82, 4), (332, 80, 3),
        (336, 82, 3), (339, 84, 2), (342, 86, 2), (344, 82, 6),
        (352, 84, 6), (360, 82, 2), (362, 79, 2), (364, 75, 3),
        (368, 79, 4), (372, 83, 4), (376, 86, 6),
    ]
    for s, m, d_s in melody:
        pos = int(round(s * step * SR))
        note = synth_lead_note(m, d_s * step * 0.90, 0.94, style="boss")
        add_circular(mel_bus, pos, pan_stereo(note, -0.08))

    mel_bus *= sidechain[:, None]
    mel_bus = circular_pingpong_delay(mel_bus, step * 3.0, feedback=0.20, wet=0.12)
    mix = buf + mel_bus
    mix = circular_reverb(mix, wet=0.13, rt60=0.58)
    return master_audio(mix, target_rms_db=-13.2, peak_limit=0.92, drive=1.22)


# =============================================================================
# 23 Overhauled Studio-Quality SFX Generators (44.1 kHz 16-bit PCM WAV)
# =============================================================================

def sfx_finalize(x: np.ndarray, peak_target: float = 0.88) -> np.ndarray:
    """Clean fade-in/out, remove DC, soft-clip peaks, normalize cleanly."""
    x = x - np.mean(x)
    fade_in = min(int(0.002 * SR), x.shape[0] // 8)
    fade_out = min(int(0.012 * SR), x.shape[0] // 4)
    if fade_in > 1:
        x[:fade_in] *= np.linspace(0.0, 1.0, fade_in)
    if fade_out > 1:
        x[-fade_out:] *= np.linspace(1.0, 0.0, fade_out)
    x = soft_clip(x, 1.15)
    pk = float(np.max(np.abs(x)) + 1e-12)
    return x * (peak_target / pk)


def gen_all_sfx() -> dict:
    clips = {}

    # 1. hover: crisp light woodblock/kalimba bubble pop (inspired by old click feel, refined)
    n = int(0.070 * SR)
    t = np.arange(n) / SR
    f = 740.0 + 260.0 * (1.0 - np.exp(-t * 45.0))
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    tone = (np.sin(ph) * 0.78 + np.sin(2.0 * ph) * 0.22 * np.exp(-t * 55.0)) * np.exp(-t * 48.0)
    tick = biquad_filter(RNG.standard_normal(n), "bpf", 3400.0, 2.2) * np.exp(-t * 280.0) * 0.22
    clips["hover"] = sfx_finalize((tone + tick), 0.56)

    # 2. click: clean modern tactile UI click
    n = int(0.068 * SR)
    t = np.arange(n) / SR
    f = 620.0 + 340.0 * np.sqrt(t / 0.068)
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    body = (0.72 * np.sin(ph) + 0.28 * np.sin(2.0 * ph) * np.exp(-t * 60.0)) * np.exp(-t * 50.0)
    snap = biquad_filter(RNG.standard_normal(n), "bpf", 2900.0, 1.8) * np.exp(-t * 310.0) * 0.25
    clips["click"] = sfx_finalize(body + snap, 0.62)

    # 3. hero_select: DISTINCT character lock-in chime! (bright E5->B5 double-chime + snappy pop)
    n = int(0.24 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    # Crisp finger-snap / lock transient
    snap = biquad_filter(RNG.standard_normal(n), "bpf", 2200.0, 1.4) * np.exp(-t * 140.0) * 0.32
    thump = np.sin(2.0 * np.pi * np.cumsum(210.0 * np.exp(-t * 28.0) + 95.0) / SR) * np.exp(-t * 34.0) * 0.42
    out += snap + thump
    # Two-note rising confident major-5th + octave bell chime (E5 -> B5 -> E6 shimmer)
    for start_s, midi, g, dec in [(0.0, 76, 0.72, 16.0), (0.052, 83, 0.85, 12.0), (0.052, 88, 0.35, 15.0)]:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        hz = midi_to_hz(midi)
        bell = (
            0.70 * np.sin(2.0 * np.pi * hz * tt)
            + 0.24 * np.sin(2.0 * np.pi * hz * 2.0 * tt) * np.exp(-tt * 22.0)
            + 0.12 * np.sin(2.0 * np.pi * hz * 3.0 * tt) * np.exp(-tt * 34.0)
        ) * np.minimum(1.0, tt / 0.003) * np.exp(-tt * dec)
        out[idx:] += bell * g
    clips["hero_select"] = sfx_finalize(out, 0.78)

    # 4. deploy: Energetic "Start Game / 确认出战" stinger (court bounce + bright triad brass/bell lift)
    n = int(0.36 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    # Punchy court bounce kick-off
    f_b = 90.0 + 140.0 * np.exp(-t * 38.0)
    out += np.sin(2.0 * np.pi * np.cumsum(f_b) / SR) * np.exp(-t * 22.0) * 0.55
    for start_s, midi, g in [(0.02, 72, 0.55), (0.065, 76, 0.62), (0.11, 79, 0.68), (0.155, 84, 0.85)]:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        hz = midi_to_hz(midi)
        st = (
            0.65 * np.sin(2.0 * np.pi * hz * tt)
            + 0.28 * np.sin(2.0 * np.pi * hz * 2.0 * tt)
            + 0.14 * np.sin(2.0 * np.pi * hz * 3.0 * tt) * np.exp(-tt * 14.0)
        ) * np.minimum(1.0, tt / 0.005) * np.exp(-tt * 8.5)
        out[idx:] += st * g
    clips["deploy"] = sfx_finalize(out, 0.82)

    # 5. bounce: Authentic rubber basketball bounce on hardwood court
    n = int(0.14 * SR)
    t = np.arange(n) / SR
    f = 86.0 + 135.0 * np.exp(-t * 34.0)
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    hollow = (0.76 * np.sin(ph) + 0.26 * np.sin(2.08 * ph) * np.exp(-t * 28.0)) * np.exp(-t * 22.0)
    ring = np.sin(2.0 * np.pi * 410.0 * t) * np.exp(-t * 58.0) * 0.24
    slap = biquad_filter(RNG.standard_normal(n), "bpf", 1550.0, 1.4) * np.exp(-t * 140.0) * 0.34
    clips["bounce"] = sfx_finalize(hollow + ring + slap, 0.78)

    # 6. dribble: Crisp energetic fast basketball dribble with woody court snap
    n = int(0.12 * SR)
    t = np.arange(n) / SR
    f = 104.0 + 175.0 * np.exp(-t * 42.0)
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    hollow = (0.74 * np.sin(ph) + 0.30 * np.sin(2.05 * ph) * np.exp(-t * 30.0)) * np.exp(-t * 25.0)
    wood = np.sin(2.0 * np.pi * 590.0 * t) * np.exp(-t * 70.0) * 0.26
    smack = biquad_filter(RNG.standard_normal(n), "bpf", 2100.0, 1.3) * np.exp(-t * 155.0) * 0.36
    clips["dribble"] = sfx_finalize(hollow + wood + smack, 0.76)

    # 7. pop: Juicy, crisp arcade hit pop (never grating even during rapid fire)
    n = int(0.095 * SR)
    t = np.arange(n) / SR
    f1 = 135.0 + 110.0 * np.exp(-t * 52.0)
    thud = np.sin(2.0 * np.pi * np.cumsum(f1) / SR) * np.exp(-t * 38.0) * 0.55
    f2 = 420.0 + 420.0 * (1.0 - np.exp(-t * 45.0))
    bubble = np.sin(2.0 * np.pi * np.cumsum(f2) / SR) * np.exp(-t * 44.0) * 0.50
    crisp = biquad_filter(RNG.standard_normal(n), "bpf", 2600.0, 1.4) * np.exp(-t * 165.0) * 0.24
    clips["pop"] = sfx_finalize(thud + bubble + crisp, 0.68)

    # 8. critical: Juicy crunchy CRIT + bright metallic sparkle
    n = int(0.18 * SR)
    t = np.arange(n) / SR
    f_lo = 115.0 + 230.0 * np.exp(-t * 44.0)
    punch = np.sin(2.0 * np.pi * np.cumsum(f_lo) / SR) * np.exp(-t * 25.0) * 0.55
    crunch = biquad_filter(RNG.standard_normal(n), "bpf", 1900.0, 0.9) * np.exp(-t * 68.0) * 0.42
    sparkle = (
        0.44 * np.sin(2.0 * np.pi * 1046.5 * t)
        + 0.34 * np.sin(2.0 * np.pi * 1568.0 * t)
        + 0.24 * np.sin(2.0 * np.pi * 2093.0 * t) * np.exp(-t * 24.0)
    ) * np.exp(-t * 18.0)
    clips["critical"] = sfx_finalize(punch + crunch + sparkle, 0.80)

    # 9. clang: Comedic frying-pan / metal-shield CLANG!
    n = int(0.22 * SR)
    t = np.arange(n) / SR
    # Inharmonic metallic modes
    modes = [(560.0, 1.0, 14.0), (1245.0, 0.68, 17.0), (1910.0, 0.48, 22.0), (2790.0, 0.30, 28.0), (3820.0, 0.18, 36.0)]
    ring = np.zeros(n)
    for hz, g, dec in modes:
        ring += g * np.sin(2.0 * np.pi * hz * t + 0.3 * np.sin(2.0 * np.pi * 95.0 * t) * np.exp(-t * 40.0)) * np.exp(-t * dec)
    impact = biquad_filter(RNG.standard_normal(n), "bpf", 3200.0, 1.2) * np.exp(-t * 150.0) * 0.45
    clips["clang"] = sfx_finalize(ring * 0.65 + impact, 0.78)

    # 10. hit: Heavy player hurt / Boss slam
    n = int(0.26 * SR)
    t = np.arange(n) / SR
    f = 44.0 + 135.0 * np.exp(-t * 24.0)
    sub = np.sin(2.0 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 12.0) * 0.85
    crunch = biquad_filter(RNG.standard_normal(n), "lpf", 1100.0, 0.9) * np.exp(-t * 28.0) * 0.52
    grit = biquad_filter(RNG.standard_normal(n), "bpf", 2200.0, 1.2) * np.exp(-t * 90.0) * 0.25
    clips["hit"] = sfx_finalize(soft_clip(sub + crunch + grit, 1.45), 0.86)

    # 11. shatter: Realistic crystalline glass/lens shatter!
    n = int(0.30 * SR)
    t = np.arange(n) / SR
    out = biquad_filter(RNG.standard_normal(n), "hpf", 2400.0, 0.8) * np.exp(-t * 36.0) * 0.42
    # Sharp initial crack
    out += biquad_filter(RNG.standard_normal(n), "bpf", 4800.0, 1.6) * np.exp(-t * 180.0) * 0.55
    # 12 sparkling staggered glass shards
    shard_freqs = [2340, 2890, 3420, 3980, 4510, 5120, 5680, 6240, 3150, 4210, 4880, 5940]
    for idx, hz in enumerate(shard_freqs):
        start = int((idx * 0.011 + (idx % 3) * 0.005) * SR)
        if start < n - 100:
            m = n - start
            tt = np.arange(m) / SR
            shard = np.sin(2.0 * np.pi * hz * tt) * np.exp(-tt * (26.0 + (idx % 4) * 8.0))
            out[start:] += shard * (0.18 - idx * 0.006)
    clips["shatter"] = sfx_finalize(out, 0.84)

    # 12. swoosh: Silky aerodynamic whoosh (smooth sweeping formant air, zero harsh static)
    n = int(0.22 * SR)
    t = np.arange(n) / SR
    noise = RNG.standard_normal(n)
    # Crossfade three clean bandpass bands over time to create a smooth resonant sweep!
    low_band = biquad_filter(noise, "bpf", 420.0, 1.3)
    mid_band = biquad_filter(noise, "bpf", 1250.0, 1.2)
    hi_band = biquad_filter(noise, "bpf", 2600.0, 1.3)
    u = t / 0.22
    w_hi = np.sin(np.pi * np.clip(u * 2.2, 0.0, 1.0)) ** 1.5
    w_mid = np.sin(np.pi * np.clip((u - 0.10) * 1.4, 0.0, 1.0)) ** 1.3
    w_lo = np.sin(np.pi * np.clip((u - 0.25) * 1.33, 0.0, 1.0)) ** 1.2
    air_tone = np.sin(2.0 * np.pi * np.cumsum(380.0 - 220.0 * u) / SR) * 0.14 * np.sin(np.pi * u)
    env = (np.sin(np.pi * u) ** 0.85) * np.exp(-t * 4.5)
    clips["swoosh"] = sfx_finalize((hi_band * w_hi * 0.48 + mid_band * w_mid * 0.65 + low_band * w_lo * 0.55 + air_tone) * env, 0.72)

    # 13. boost: Glistening magical power-up arpeggio (C5->E5->G5->B5->C6)
    n = int(0.32 * SR)
    out = np.zeros(n)
    notes = [(0.0, 72, 0.58), (0.042, 76, 0.64), (0.084, 79, 0.70), (0.126, 83, 0.74), (0.168, 84, 0.88)]
    for start_s, midi, g in notes:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        hz = midi_to_hz(midi)
        sig = (
            0.68 * np.sin(2.0 * np.pi * hz * tt)
            + 0.24 * np.sin(2.0 * np.pi * hz * 2.0 * tt) * np.exp(-tt * 14.0)
            + 0.12 * np.sin(2.0 * np.pi * hz * 3.0 * tt) * np.exp(-tt * 22.0)
        ) * np.minimum(1.0, tt / 0.004) * np.exp(-tt * 10.5)
        out[idx:] += sig * g
    clips["boost"] = sfx_finalize(out, 0.78)

    # 14. kernel: Delightful addictive coin/corn double-ping (B5 -> E6)
    n = int(0.14 * SR)
    out = np.zeros(n)
    for start_s, midi, g, dec in [(0.0, 83, 0.68, 34.0), (0.036, 88, 0.90, 22.0)]:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        hz = midi_to_hz(midi)
        ping = (
            0.78 * np.sin(2.0 * np.pi * hz * tt)
            + 0.20 * np.sin(2.0 * np.pi * hz * 2.0 * tt) * np.exp(-tt * 35.0)
        ) * np.minimum(1.0, tt / 0.002) * np.exp(-tt * dec)
        out[idx:] += ping * g
    clips["kernel"] = sfx_finalize(out, 0.56)

    # 15. finish: Celebratory stage-clear brass/bell cadence (C5 -> E5 -> G5 -> C6 + warm chord)
    n = int(0.52 * SR)
    out = np.zeros(n)
    seq = [
        (0.00, [72], 0.10, 0.60),
        (0.085, [76], 0.10, 0.66),
        (0.170, [79], 0.10, 0.72),
        (0.255, [72, 76, 79, 84], 0.24, 0.90),
    ]
    for start_s, midis, dur, g in seq:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        chord_sig = np.zeros(m)
        for midi in midis:
            hz = midi_to_hz(midi)
            chord_sig += (
                0.65 * np.sin(2.0 * np.pi * hz * tt)
                + 0.25 * np.sin(2.0 * np.pi * hz * 2.0 * tt)
                + 0.12 * np.sin(2.0 * np.pi * hz * 3.0 * tt) * np.exp(-tt * 10.0)
            )
        chord_sig /= math.sqrt(len(midis))
        env = np.minimum(1.0, tt / 0.006) * np.exp(-tt * (14.0 if dur < 0.15 else 6.8))
        out[idx:] += chord_sig * env * g
    clips["finish"] = sfx_finalize(out, 0.80)

    # 16. fanfare: Grand triumphant achievement/victory brass fanfare!
    n = int(0.62 * SR)
    out = np.zeros(n)
    seq = [
        (0.00, [67, 72], 0.09, 0.62),
        (0.09, [72, 76], 0.09, 0.68),
        (0.18, [76, 79], 0.09, 0.74),
        (0.27, [72, 76, 79, 84, 88], 0.34, 0.95),
    ]
    for start_s, midis, dur, g in seq:
        idx = int(start_s * SR)
        m = n - idx
        tt = np.arange(m) / SR
        cs = np.zeros(m)
        for midi in midis:
            hz = midi_to_hz(midi)
            for k in range(1, 6):
                cs += np.sin(2.0 * np.pi * hz * k * tt) * (0.65 / (k ** 1.1))
        cs /= math.sqrt(len(midis))
        env = np.minimum(1.0, tt / 0.010) * np.exp(-tt * (12.0 if dur < 0.15 else 5.2))
        out[idx:] += biquad_filter(cs * env, "lpf", 3800.0, 0.8) * g
    clips["fanfare"] = sfx_finalize(out, 0.84)

    # 17. lose: Comedic cartoon sad trombone ("wah - wah - wah - waaaah~")
    n = int(0.66 * SR)
    out = np.zeros(n)
    notes = [(0.00, 63, 0.13, False), (0.14, 62, 0.13, False), (0.28, 61, 0.13, False), (0.42, 60, 0.23, True)]
    for start_s, midi, dur, bend in notes:
        idx = int(start_s * SR)
        m = min(int((dur + 0.04) * SR), n - idx)
        tt = np.arange(m) / SR
        hz0 = midi_to_hz(midi)
        if bend:
            f = hz0 * (1.0 - 0.12 * (tt / max(dur, 0.01)) + 0.02 * np.sin(2.0 * np.pi * 6.5 * tt))
        else:
            f = hz0 * (1.0 - 0.02 * (tt / max(dur, 0.01)))
        ph = 2.0 * np.pi * np.cumsum(f) / SR
        brass = (
            0.55 * np.sin(ph)
            + 0.32 * np.sin(2.0 * ph)
            + 0.20 * np.sin(3.0 * ph)
            + 0.12 * np.sin(4.0 * ph)
        )
        env = np.minimum(1.0, tt / 0.014) * np.where(tt < dur, 1.0, np.exp(-(tt - dur) * 28.0))
        out[idx:idx + m] += biquad_filter(brass * env, "lpf", 1600.0, 1.1) * 0.78
    clips["lose"] = sfx_finalize(out, 0.80)

    # 18. horn: Dual-tone comedic cheer-bus air horn!
    n = int(0.42 * SR)
    t = np.arange(n) / SR
    scoop = 1.0 - 0.045 * np.exp(-t * 38.0)
    horn = np.zeros(n)
    for hz in (311.13, 392.00):  # Eb4 + G4 major third honk
        ph = 2.0 * np.pi * np.cumsum(hz * scoop) / SR
        for k in range(1, 9):
            horn += np.sin(k * ph) * (1.0 / (k ** 0.95))
    horn = biquad_filter(horn, "bpf", 920.0, 0.65)
    env = np.minimum(1.0, t / 0.016) * np.where(t < 0.34, 1.0, np.exp(-(t - 0.34) * 26.0))
    clips["horn"] = sfx_finalize(soft_clip(horn * env, 1.35), 0.78)

    # 19. whistle: Authentic referee pea-whistle with ~34Hz flutter trill!
    n = int(0.38 * SR)
    t = np.arange(n) / SR
    pea = 0.5 + 0.5 * np.sin(2.0 * np.pi * 34.0 * t)
    f = 2480.0 + 210.0 * pea + 140.0 * np.minimum(1.0, t / 0.06)
    ph = 2.0 * np.pi * np.cumsum(f) / SR
    tone = np.sin(ph) * (0.68 + 0.32 * pea) + 0.14 * np.sin(2.0 * ph)
    breath = biquad_filter(RNG.standard_normal(n), "bpf", 3200.0, 1.6) * 0.20
    env = np.minimum(1.0, t / 0.015) * np.where(t < 0.31, 1.0, np.exp(-(t - 0.31) * 28.0))
    clips["whistle"] = sfx_finalize((tone + breath) * env, 0.72)

    # 20. slap: Crisp hilarious comic palm slap!
    n = int(0.115 * SR)
    t = np.arange(n) / SR
    noise = RNG.standard_normal(n)
    crack = biquad_filter(noise, "bpf", 2100.0, 1.0) * np.exp(-t * 85.0) * 0.85
    palm = biquad_filter(noise, "bpf", 880.0, 1.4) * np.exp(-t * 48.0) * 0.65
    snap_tone = np.sin(2.0 * np.pi * np.cumsum(480.0 * np.exp(-t * 60.0) + 160.0) / SR) * np.exp(-t * 65.0) * 0.45
    clips["slap"] = sfx_finalize(crack + palm + snap_tone, 0.84)

    # 21. shutter: Authentic DSLR 2-stage mechanical click-clack + brief flash whine!
    n = int(0.12 * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for ms, fc, g in [(0.0, 3200.0, 0.90), (24.0, 2400.0, 0.76)]:
        idx = int(ms * 0.001 * SR)
        m = n - idx
        tt = np.arange(m) / SR
        clk = biquad_filter(RNG.standard_normal(m), "bpf", fc, 1.5) * np.exp(-tt * 220.0)
        mech = np.sin(2.0 * np.pi * (fc * 0.35) * tt) * np.exp(-tt * 260.0) * 0.45
        out[idx:] += (clk + mech) * g
    # Subtle flash charge chirp
    whine = np.sin(2.0 * np.pi * np.cumsum(2900.0 + 1800.0 * (t / 0.12)) / SR) * np.exp(-t * 28.0) * 0.10
    clips["shutter"] = sfx_finalize(out + whine, 0.78)

    # 22. boing: Hilarious elastic spring/jaw-harp BOING!
    n = int(0.24 * SR)
    t = np.arange(n) / SR
    u = t / 0.24
    base_f = 155.0 + 315.0 * (1.0 - np.exp(-t * 14.0))
    wobble = 1.0 + 0.17 * np.sin(2.0 * np.pi * 26.0 * t) * np.exp(-t * 6.5)
    ph = 2.0 * np.pi * np.cumsum(base_f * wobble) / SR
    twang = (
        0.58 * np.sin(ph)
        + 0.32 * np.sin(2.0 * ph)
        + 0.18 * np.sin(3.0 * ph)
        + 0.10 * np.sin(4.0 * ph)
    )
    env = np.minimum(1.0, t / 0.005) * np.exp(-t * 8.5)
    clips["boing"] = sfx_finalize(biquad_filter(twang * env, "lpf", 2600.0, 1.2), 0.80)

    # 23. cluck: Adorable comedic two-syllable chicken BAWK-bawk!
    n = int(0.23 * SR)
    out = np.zeros(n)
    # Two syllables: short sharp "buk" + expressive rising-falling "BAAWK!"
    for start_s, dur, f_start, f_peak, f_end, g in [
        (0.00, 0.072, 420.0, 690.0, 520.0, 0.72),
        (0.088, 0.132, 460.0, 860.0, 540.0, 0.96),
    ]:
        idx = int(start_s * SR)
        m = min(int(dur * SR), n - idx)
        tt = np.arange(m) / SR
        u = tt / dur
        f = np.where(u < 0.45, f_start + (f_peak - f_start) * (u / 0.45), f_peak + (f_end - f_peak) * ((u - 0.45) / 0.55))
        f += 28.0 * np.sin(2.0 * np.pi * 42.0 * tt)  # throaty vibrato
        ph = 2.0 * np.pi * np.cumsum(f) / SR
        # Rich glottal wave filtered through two vocal formants (780 Hz + 1750 Hz)
        raw = np.zeros(m)
        for k in range(1, 8):
            raw += np.sin(k * ph) * (1.0 / (k ** 0.7))
        f1 = biquad_filter(raw, "bpf", 820.0, 2.2)
        f2 = biquad_filter(raw, "bpf", 1820.0, 2.6) * 0.75
        env = np.minimum(1.0, tt / 0.007) * (1.0 - np.clip((u - 0.72) / 0.28, 0.0, 1.0) ** 1.6)
        out[idx:idx + m] += (f1 + f2) * env * g
    clips["cluck"] = sfx_finalize(out, 0.80)

    return clips


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    print(f"Synthesizing studio audio into {OUT_DIR} ...")

    sfx_clips = gen_all_sfx()
    for name, audio in sfx_clips.items():
        path = os.path.join(OUT_DIR, f"sfx_{name}.wav")
        write_wav_pcm16(path, audio)
        dur = len(audio) / SR
        rms = 20.0 * math.log10(math.sqrt(float(np.mean(audio ** 2)) + 1e-12))
        pk = float(np.max(np.abs(audio)))
        print(f"  [SFX] sfx_{name}.wav  {dur*1000:5.0f}ms  RMS={rms:5.1f}dB  peak={pk:.2f}")

    bgms = [
        ("bgm_title", generate_bgm_title),
        ("bgm_locker", generate_bgm_locker),
        ("bgm_battle", generate_bgm_battle),
        ("bgm_boss", generate_bgm_boss),
    ]
    for name, fn in bgms:
        stereo = fn()
        path = os.path.join(OUT_DIR, f"{name}.ogg")
        write_ogg_vorbis(path, stereo, quality=6.0)
        dur = stereo.shape[0] / SR
        rms = 20.0 * math.log10(math.sqrt(float(np.mean(stereo ** 2)) + 1e-12))
        pk = float(np.max(np.abs(stereo)))
        seam = float(np.max(np.abs(stereo[0] - stereo[-1])))
        kb = os.path.getsize(path) / 1024.0
        print(f"  [BGM] {name}.ogg  {dur:5.2f}s  {kb:6.1f}KB  RMS={rms:5.1f}dB  peak={pk:.2f}  loop_seam={seam:.4f}")

    print("Done! All 23 SFX and 4 BGM tracks generated cleanly.")


if __name__ == "__main__":
    main()
