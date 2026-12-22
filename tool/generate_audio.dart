// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  final outputDir = Directory('assets/audio');
  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  // 1. Correct Tap: High bright bell/chime (C6 -> E6 -> G6)
  File('assets/audio/correct_tap.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.28,
      synthesize: (t) {
        final env = math.exp(-t * 14.0);
        final tone1 = math.sin(2 * math.pi * 1046.50 * t); // C6
        final tone2 = math.sin(2 * math.pi * 1318.51 * t) * 0.7; // E6
        final tone3 = math.sin(2 * math.pi * 1567.98 * t) * 0.5; // G6
        return (tone1 + tone2 + tone3) * env * 0.6;
      },
    ),
  );

  // 2. Wrong Tap: Short damped low thud / error tone (160Hz -> 80Hz)
  File('assets/audio/wrong_tap.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.22,
      synthesize: (t) {
        final env = math.exp(-t * 18.0);
        final freq = 160.0 - (t * 350.0).clamp(0.0, 80.0);
        final tone = math.sin(2 * math.pi * freq * t);
        final grit = math.sin(2 * math.pi * (freq * 2.5) * t) * 0.3;
        return (tone + grit) * env * 0.7;
      },
    ),
  );

  // 3. Miss: Soft descending waterdrop tone (440Hz -> 260Hz)
  File('assets/audio/miss.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.32,
      synthesize: (t) {
        final env = math.exp(-t * 9.0);
        final freq = 440.0 - (t * 500.0).clamp(0.0, 180.0);
        return math.sin(2 * math.pi * freq * t) * env * 0.5;
      },
    ),
  );

  // 4. Combo Burst: Bright sparkling triple chime
  File('assets/audio/combo.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.40,
      synthesize: (t) {
        double s = 0.0;
        if (t >= 0.0) {
          final t1 = t;
          s += math.sin(2 * math.pi * 1174.66 * t1) * math.exp(-t1 * 12.0) * 0.5;
        }
        if (t >= 0.08) {
          final t2 = t - 0.08;
          s += math.sin(2 * math.pi * 1479.98 * t2) * math.exp(-t2 * 12.0) * 0.6;
        }
        if (t >= 0.16) {
          final t3 = t - 0.16;
          s += math.sin(2 * math.pi * 1760.00 * t3) * math.exp(-t3 * 10.0) * 0.7;
        }
        return s.clamp(-1.0, 1.0);
      },
    ),
  );

  // 5. Level Win: Grand triumphant fanfare chord
  File('assets/audio/level_win.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 1.2,
      synthesize: (t) {
        final env = (t < 0.1 ? (t / 0.1) : 1.0) * math.exp(-t * 2.5);
        final c = math.sin(2 * math.pi * 523.25 * t);
        final e = math.sin(2 * math.pi * 659.25 * t) * 0.8;
        final g = math.sin(2 * math.pi * 783.99 * t) * 0.7;
        final highC = math.sin(2 * math.pi * 1046.50 * t) * 0.6;
        final sparkle = math.sin(2 * math.pi * 2093.00 * t) * 0.2 * math.exp(-t * 6.0);
        return (c + e + g + highC + sparkle) * env * 0.35;
      },
    ),
  );

  // 6. Level Fail: Gentle melancholy descending tone
  File('assets/audio/level_fail.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.75,
      synthesize: (t) {
        final env = math.exp(-t * 4.0);
        final freq = 392.0 - (t * 180.0);
        final tone = math.sin(2 * math.pi * freq * t);
        return tone * env * 0.5;
      },
    ),
  );

  // 7. Button Click: Snappy 25ms tactile tick
  File('assets/audio/button_click.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.035,
      synthesize: (t) {
        final env = math.exp(-t * 80.0);
        return math.sin(2 * math.pi * 1800.0 * t) * env * 0.6;
      },
    ),
  );

  // 8. Countdown Tick: Short mid-high cue
  File('assets/audio/countdown.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.10,
      synthesize: (t) {
        final env = math.exp(-t * 30.0);
        return math.sin(2 * math.pi * 880.0 * t) * env * 0.6;
      },
    ),
  );

  // 9. Countdown GO: High bright start beep
  File('assets/audio/countdown_go.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 0.26,
      synthesize: (t) {
        final env = math.exp(-t * 12.0);
        final t1 = math.sin(2 * math.pi * 1320.0 * t);
        final t2 = math.sin(2 * math.pi * 1760.0 * t) * 0.5;
        return (t1 + t2) * env * 0.6;
      },
    ),
  );

  // 10. Background Music Loop: Soothing atmospheric arpeggiated ambient synth (4.0s seamless loop)
  File('assets/audio/bg_music_loop.wav').writeAsBytesSync(
    _generateWav(
      durationSeconds: 4.0,
      synthesize: (t) {
        // Pentatonic scale notes (F3, A3, C4, D4, F4, G4, A4, C5)
        final notes = [174.61, 220.00, 261.63, 293.66, 349.23, 392.00, 440.00, 523.25];
        final step = (t * 4.0).floor() % 16;
        final noteIdx = [0, 2, 4, 6, 7, 5, 4, 2, 1, 3, 5, 7, 6, 4, 2, 0][step];
        final noteFreq = notes[noteIdx % notes.length];
        
        final notePhase = (t * 4.0) - (t * 4.0).floor();
        final env = math.sin(notePhase * math.pi) * 0.25;

        final padFreq = 174.61; // F3 root drone
        final pad = math.sin(2 * math.pi * padFreq * t) * 0.08 +
                    math.sin(2 * math.pi * (padFreq * 1.5) * t) * 0.05;

        final lead = math.sin(2 * math.pi * noteFreq * t) * env;
        return (pad + lead).clamp(-0.8, 0.8);
      },
    ),
  );

  print('Successfully synthesized 10 clean arcade audio WAV files into assets/audio/');
}

Uint8List _generateWav({
  required double durationSeconds,
  required double Function(double t) synthesize,
  int sampleRate = 44100,
}) {
  final numSamples = (durationSeconds * sampleRate).toInt();
  final byteRate = sampleRate * 2; // 16-bit mono
  final blockAlign = 2;
  final subChunk2Size = numSamples * 2;
  final chunkSize = 36 + subChunk2Size;

  final header = Uint8List(44);
  final bdata = ByteData.sublistView(header);

  // RIFF Chunk
  bdata.setUint8(0, 0x52); // 'R'
  bdata.setUint8(1, 0x49); // 'I'
  bdata.setUint8(2, 0x46); // 'F'
  bdata.setUint8(3, 0x46); // 'F'
  bdata.setUint32(4, chunkSize, Endian.little);
  bdata.setUint8(8, 0x57);  // 'W'
  bdata.setUint8(9, 0x41);  // 'A'
  bdata.setUint8(10, 0x56); // 'V'
  bdata.setUint8(11, 0x45); // 'E'

  // fmt Subchunk
  bdata.setUint8(12, 0x66); // 'f'
  bdata.setUint8(13, 0x6D); // 'm'
  bdata.setUint8(14, 0x74); // 't'
  bdata.setUint8(15, 0x20); // ' '
  bdata.setUint32(16, 16, Endian.little); // Subchunk1Size
  bdata.setUint16(20, 1, Endian.little);  // AudioFormat (PCM = 1)
  bdata.setUint16(22, 1, Endian.little);  // NumChannels (1 = Mono)
  bdata.setUint32(24, sampleRate, Endian.little);
  bdata.setUint32(28, byteRate, Endian.little);
  bdata.setUint16(32, blockAlign, Endian.little);
  bdata.setUint16(34, 16, Endian.little); // BitsPerSample

  // data Subchunk
  bdata.setUint8(36, 0x64); // 'd'
  bdata.setUint8(37, 0x61); // 'a'
  bdata.setUint8(38, 0x74); // 't'
  bdata.setUint8(39, 0x61); // 'a'
  bdata.setUint32(40, subChunk2Size, Endian.little);

  final sampleBytes = Uint8List(subChunk2Size);
  final sampleData = ByteData.sublistView(sampleBytes);

  for (int i = 0; i < numSamples; i++) {
    final t = i / sampleRate;
    final sample = (synthesize(t).clamp(-1.0, 1.0) * 32767.0).toInt();
    sampleData.setInt16(i * 2, sample, Endian.little);
  }

  final wav = BytesBuilder();
  wav.add(header);
  wav.add(sampleBytes);
  return wav.toBytes();
}
