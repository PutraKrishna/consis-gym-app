import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('aset bunyi timer terdaftar, WAV valid dan tidak senyap', () async {
    final ByteData data = await rootBundle.load('assets/sounds/rest_done.wav');
    expect(data.lengthInBytes, greaterThan(10000));

    final Uint8List bytes = data.buffer.asUint8List();
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');

    // PCM 16-bit mono mulai offset 44; pastikan ada sampel yang benar-benar
    // berbunyi (bukan file kosong).
    final ByteData samples = ByteData.sublistView(bytes, 44);
    int peak = 0;
    for (int i = 0; i + 1 < samples.lengthInBytes; i += 2) {
      final int value = samples.getInt16(i, Endian.little).abs();
      if (value > peak) peak = value;
    }
    expect(peak, greaterThan(8000));
  });
}
