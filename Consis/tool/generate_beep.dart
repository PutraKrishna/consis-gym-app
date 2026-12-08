// Generates assets/sounds/rest_done.wav: a short, loud two-tone beep pattern
// used when the rest timer completes. Run with: dart run tool/generate_beep.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int sampleRate = 44100;

void main() {
  final List<double> samples = <double>[];

  void tone(double frequency, double seconds, {double gain = 0.65}) {
    final int count = (seconds * sampleRate).round();
    const double fade = 0.006;
    for (int i = 0; i < count; i++) {
      final double t = i / sampleRate;
      final double envelope = math.min(
        1,
        math.min(t / fade, (seconds - t) / fade),
      );
      samples.add(
        math.sin(2 * math.pi * frequency * t) * gain * envelope,
      );
    }
  }

  void silence(double seconds) {
    final int count = (seconds * sampleRate).round();
    for (int i = 0; i < count; i++) {
      samples.add(0);
    }
  }

  void pattern() {
    tone(880, 0.16);
    silence(0.06);
    tone(1174.66, 0.22);
    silence(0.10);
    tone(880, 0.16);
    silence(0.06);
    tone(1174.66, 0.30);
  }

  pattern();
  silence(0.25);
  pattern();
  silence(0.35);

  final int dataLength = samples.length * 2;
  final ByteData header = ByteData(44);
  void ascii(int offset, String value) {
    for (int i = 0; i < value.length; i++) {
      header.setUint8(offset + i, value.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  header.setUint32(4, 36 + dataLength, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little); // PCM
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  header.setUint32(40, dataLength, Endian.little);

  final ByteData audio = ByteData(dataLength);
  for (int i = 0; i < samples.length; i++) {
    final double value = samples[i].clamp(-1.0, 1.0);
    audio.setInt16(i * 2, (value * 32767).round(), Endian.little);
  }

  final Directory dir = Directory('assets/sounds')..createSync(recursive: true);
  final File file = File('${dir.path}/rest_done.wav');
  file.writeAsBytesSync(<int>[
    ...header.buffer.asUint8List(),
    ...audio.buffer.asUint8List(),
  ]);
  stdout.writeln('Wrote ${file.path} (${file.lengthSync()} bytes)');
}
