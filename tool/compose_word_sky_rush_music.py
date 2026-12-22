"""Render the original Word Sky Rush gameplay score using NumPy and FFmpeg."""
from pathlib import Path
import math
import subprocess

import imageio_ffmpeg
import numpy as np

RATE = 32000
BEAT = 60 / 84
BARS = 40
FRAMES = round(RATE * BEAT * 4 * BARS)
rng = np.random.default_rng(814263)
mix = np.zeros((FRAMES, 2), dtype=np.float64)

# Open voicings leave room for taps. One row per bar, repeated with alternate leads.
harmony = (
    (43, (55, 59, 62, 66)), (42, (54, 57, 62, 64)),
    (40, (55, 59, 62, 66)), (36, (55, 59, 62, 64)),
    (45, (55, 57, 60, 64)), (47, (54, 57, 62, 66)),
    (36, (55, 59, 62, 64)), (38, (54, 57, 60, 64)),
)
# Beat offsets and MIDI pitches. Spaces between phrases give the score its shape.
themes = (
    (
        ((.5,71),(1.5,74),(2.75,76)), ((.25,74),(1.75,69),(3,66)),
        ((.75,67),(2,71),(3.25,74)), ((.5,72),(2,71)),
        ((.25,69),(1.5,72),(3,76)), ((.5,74),(1.75,71),(3.25,69)),
        ((.5,67),(2,71)), ((.75,69),(2.25,66)),
    ),
    (
        ((.75,74),(1.75,78),(3,79)), ((.5,76),(2,74)),
        ((.25,71),(1.25,74),(2.75,78)), ((.5,76),(1.75,72),(3,71)),
        ((.75,72),(2.5,76)), ((.25,74),(1.5,78),(3.25,76)),
        ((.5,74),(2.25,71),(3.5,67)), ((.75,69),(2.5,66)),
    ),
    (
        ((1,67),(2.5,71)), ((.75,69),(2,74),(3.25,76)),
        ((.5,74),(2.75,71)), ((1,72),(3,67)),
        ((.5,69),(1.75,76),(3,72)), ((.75,74),(2.75,71)),
        ((.5,67),(1.75,71),(3,74)), ((.75,72),(2.25,69)),
    ),
    (
        ((.25,71),(1.75,74),(3.5,78)), ((.5,76),(2.5,69)),
        ((.5,67),(1.75,71),(3.25,74)), ((.75,76),(2.5,72)),
        ((.25,72),(1.5,76),(3.25,79)), ((.5,78),(2.25,74)),
        ((.75,76),(2.5,71)), ((.5,69),(1.75,66),(3,64)),
    ),
    (
        ((.75,67),(1.75,71),(2.75,76)), ((.5,74),(2,69),(3.25,66)),
        ((1,71),(2.75,74)), ((.5,76),(2,72),(3.25,71)),
        ((.75,69),(2.25,72)), ((.5,74),(1.75,71),(3.25,69)),
        ((.75,67),(2.5,71)), ((.75,69),(2,66),(3.25,69)),
    ),
)


def place(signal, position, pan, level):
    start = round(position * BEAT * RATE) % FRAMES
    n = min(len(signal), FRAMES - start)
    gains = np.array([math.sqrt((1 - pan) / 2), math.sqrt((1 + pan) / 2)]) * level
    mix[start:start + n] += signal[:n, None] * gains
    if n < len(signal):
        mix[:len(signal) - n] += signal[n:, None] * gains


def play(note, position, kind, pan, level):
    f = 440 * 2 ** ((note - 69) / 12)
    duration = {'piano': 3.8, 'kalimba': 1.6, 'air': 4.3}[kind]
    t = np.arange(round(RATE * duration)) / RATE
    phase = 2 * np.pi * f * t
    if kind == 'piano':
        sound = np.zeros_like(t)
        for h, weight in enumerate((1, .38, .22, .09, .039, .016), 1):
            decay = (1.6 + .75 * h) * (f / 240) ** .24
            partial = phase * h * (1 + .00019 * h * h)
            sound += weight * np.exp(-t * decay) * (
                .86 * np.sin(partial) + .14 * np.sin(partial * 1.0021)
            )
        sound *= 1 - np.exp(-t * 460)
    elif kind == 'kalimba':
        sound = (np.sin(phase) * np.exp(-t * 4.6)
                 + .20 * np.sin(phase * 2.76) * np.exp(-t * 14)
                 + .046 * np.sin(phase * 5.31) * np.exp(-t * 24))
        sound *= 1 - np.exp(-t * 320)
    else:
        envelope = np.sin(np.pi * np.minimum(1, t / duration)) ** 1.65
        shimmer = .2 * np.sin(phase * 1.0024 + .18 * np.sin(t * 1.2))
        sound = envelope * (.7 * np.sin(phase) + shimmer + .068 * np.sin(2 * phase))
    sound *= np.minimum(1, (duration - t) * 10)
    place(sound, position, pan, level)


for bar in range(BARS):
    section, index = divmod(bar, 8)
    root, voicing = harmony[index]
    start = bar * 4
    play(root, start, 'piano', -.14, .14)
    play(root + 12, start + 2.06, 'piano', -.20, .054)
    for beat, note in zip((.04, .76, 1.58, 2.37, 3.12), (*voicing, voicing[1])):
        play(note, start + beat + rng.uniform(-.024, .024), 'piano', -.37, rng.uniform(.055, .083))
    for note in (voicing[0], voicing[2]):
        play(note, start - .72, 'air', .20, .030)
    for i, (beat, note) in enumerate(themes[section][index]):
        play(note, start + beat + rng.uniform(-.019, .019), 'piano', .13,
             (.220 if i == 0 else .168) * rng.uniform(.91, 1.09))
    if (index + section) % 3 != 2:
        play(voicing[2] + 12, start + (2.68 if index % 2 == 0 else 1.31),
             'kalimba', .44, .071)
    if index in (3, 7):
        play(voicing[1] + 12, start + 3.58, 'kalimba', -.37, .049)

# Short stereo reflections are circular, including tails at the musical wrap.
dry = mix.copy()
for delay, gain, cross in [(.054,.15,True),(.097,.10,False),(.158,.067,True),
                           (.233,.045,False),(.323,.032,True),(.407,.018,False)]:
    mix += gain * np.roll(dry[:, ::-1] if cross else dry, round(delay * RATE), axis=0)

mix -= mix.mean(axis=0)
mix *= .67 / np.abs(mix).max()
target = Path(__file__).resolve().parents[1] / 'assets/audio/sky_garden.ogg'
subprocess.run([
    imageio_ffmpeg.get_ffmpeg_exe(), '-hide_banner', '-loglevel', 'error', '-y',
    '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', 'pipe:0',
    '-c:a', 'libvorbis', '-q:a', '3', '-map_metadata', '-1',
    '-metadata', 'title=Sky Garden', str(target),
], input=mix.astype('<f4').tobytes(), check=True)

decoded = subprocess.check_output([
    imageio_ffmpeg.get_ffmpeg_exe(), '-hide_banner', '-loglevel', 'error',
    '-i', str(target), '-f', 'f32le', 'pipe:1',
])
pcm = np.frombuffer(decoded, dtype='<f4').reshape(-1, 2)
step = np.max(np.abs(pcm[0] - pcm[-1]))
assert abs(len(pcm) - FRAMES) < 1024 and step < .035
print(f'{len(pcm) / RATE:.3f}s | {target.stat().st_size:,} bytes | '
      f'peak {np.abs(pcm).max():.3f} | wrap sample step {step:.5f}')

# The same master in the native AAC container for Apple and other players.
alternate = target.with_suffix('.m4a')
subprocess.run([
    imageio_ffmpeg.get_ffmpeg_exe(), '-hide_banner', '-loglevel', 'error', '-y',
    '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', 'pipe:0',
    '-c:a', 'aac', '-b:a', '64k', '-movflags', '+faststart', '-map_metadata', '-1',
    '-metadata', 'title=Sky Garden', str(alternate),
], input=mix.astype('<f4').tobytes(), check=True)
print(f'AAC alternative: {alternate.stat().st_size:,} bytes')
