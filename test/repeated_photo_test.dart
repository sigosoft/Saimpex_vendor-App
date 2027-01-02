import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/repeated_photo.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('repeated_photo'));
  tearDown(() => dir.deleteSync(recursive: true));

  Future<String> pick(String upload, String content) async {
    final f = File('${dir.path}/picked_$upload')..writeAsStringSync(content);
    final out = '${dir.path}/$upload';
    await rememberPickedPhoto(pickedPath: f.path, uploadPath: out);
    return out;
  }

  test('names the options and extras that share one picked photo', () async {
    final fanta = await pick('1.jpg', 'chilli');
    final coca = await pick('2.jpg', 'chilli');
    final frit = await pick('3.jpg', 'fries');
    final spicy = await pick('4.jpg', 'chilli');
    expect(
      namesSharingAPhoto([
        (name: 'FANTA', imagePath: fanta),
        (name: 'COCA', imagePath: coca),
        (name: 'FRIT', imagePath: frit),
        (name: 'SPICY', imagePath: spicy),
      ]),
      [
        ['FANTA', 'COCA', 'SPICY'],
      ],
    );
  });

  test('different, missing or unread photos give no warning', () async {
    final a = await pick('5.jpg', 'fanta');
    final b = await pick('6.jpg', 'coca');
    await rememberPickedPhoto(
      pickedPath: '${dir.path}/gone.jpg',
      uploadPath: 'x.jpg',
    );
    expect(
      namesSharingAPhoto([
        (name: 'FANTA', imagePath: a),
        (name: 'COCA', imagePath: b),
        (name: 'RIZ', imagePath: null),
        (name: 'EAU', imagePath: null),
        (name: 'THE', imagePath: 'x.jpg'),
        (name: 'JUS', imagePath: 'x.jpg'),
      ]),
      isEmpty,
    );
  });
}
