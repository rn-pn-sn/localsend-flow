import 'package:localsend_app/flow/receive/message_auto_accept.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/util/message_preview.dart';
import 'package:localsend_isolates/model/dto/file_dto.dart';
import 'package:localsend_isolates/model/file_type.dart';
import 'package:test/test.dart';

void main() {
  test('a favorite saved before auto-accept loads with it off', () {
    final device = FavoriteDevice.fromJson(<String, dynamic>{
      'id': '1',
      'fingerprint': 'fp',
      'ip': '1.2.3.4',
      'port': 1,
      'alias': 'A',
    });

    expect(device.autoAcceptMessages, isFalse);
    expect(FavoriteDevice.fromJson(device.toJson()).autoAcceptMessages, isFalse);
    expect(FavoriteDevice.fromJson(device.copyWith(autoAcceptMessages: true).toJson()).autoAcceptMessages, isTrue);
  });

  test('auto-accept copies a short message and leaves everything else on the receive screen', () {
    expect(accepts(enabled: true, files: [textFile('hello')]), isTrue);
    expect(accepts(enabled: false, files: [textFile('hello')]), isFalse);
    expect(accepts(enabled: true, files: [textFile('https://example.com')]), isFalse);
    expect(accepts(enabled: true, files: [textFile('see https://example.com')]), isTrue);
    expect(accepts(enabled: true, files: [textFile('example.com')]), isTrue);
    expect(accepts(enabled: true, files: [textFile('notes', omitPreview: true)]), isFalse);
    expect(
      accepts(
        enabled: true,
        files: [
          textFile('one'),
          textFile('two', name: 'b.txt'),
        ],
      ),
      isFalse,
    );
    expect(accepts(enabled: true, files: [imageFile()]), isFalse);
    expect(isReceiveMessageLink('https://example.com'), isTrue);
    expect(isReceiveMessageLink('see https://example.com'), isFalse);
  });
}

bool accepts({required bool enabled, required List<FileDto> files}) {
  return shouldAutoAcceptMessage(enabled: enabled, message: extractMessagePreview(files));
}

FileDto textFile(String body, {String name = 'a.txt', bool omitPreview = false}) {
  return FileDto(
    id: name,
    fileName: name,
    size: body.length,
    fileType: FileType.text,
    hash: null,
    preview: omitPreview ? null : body,
    metadata: null,
  );
}

FileDto imageFile() {
  return const FileDto(
    id: 'img',
    fileName: 'shot.png',
    size: 12,
    fileType: FileType.image,
    hash: null,
    preview: null,
    metadata: null,
  );
}
