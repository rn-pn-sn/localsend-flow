import 'dart:io';

import 'package:flutter/material.dart';
import 'package:localsend_app/flow/favorites/favorite_flow.dart';
import 'package:localsend_app/flow/receive/flow_action.dart';
import 'package:localsend_app/flow/receive/receive_flow.dart';
import 'package:localsend_app/model/persistence/favorite_device.dart';
import 'package:localsend_app/model/persistence/receive_history_entry.dart';
import 'package:localsend_isolates/model/file_type.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  test('a favorite saved before flows still loads with none', () {
    final device = FavoriteDevice.fromJson(<String, dynamic>{
      'id': '1',
      'fingerprint': 'fp',
      'ip': '1.2.3.4',
      'port': 1,
      'alias': 'A',
    });

    expect(device.flows, isEmpty);
    expect(FavoriteDevice.fromJson(device.toJson()).flows, isEmpty);
  });

  test('a flow keeps its name, folder, icon and filter', () {
    final device = FavoriteDevice(
      id: '1',
      fingerprint: 'fp',
      ip: '1.2.3.4',
      port: 1,
      alias: 'A',
      flows: [
        FavoriteFlow(
          name: 'Photos',
          directory: r'C:\Photos',
          icon: Icons.star.codePoint,
          filter: 'photo.jpg',
          action: r'C:\app.exe',
          passReceivedFile: true,
        ),
      ],
    );

    final restored = FavoriteDevice.fromJson(device.toJson()).flows.single;
    expect(restored.name, 'Photos');
    expect(restored.directory, r'C:\Photos');
    expect(restored.icon, Icons.star.codePoint);
    expect(restored.filter, 'photo.jpg');
    expect(restored.action, r'C:\app.exe');
    expect(restored.passReceivedFile, isTrue);
    expect(favoriteFlowIcon(restored.icon), Icons.star);
  });

  test('a flow saved before filters loads with none', () {
    final device = FavoriteDevice.fromJson(<String, dynamic>{
      'id': '1',
      'fingerprint': 'fp',
      'ip': '1.2.3.4',
      'port': 1,
      'alias': 'A',
      'flows': [
        {'name': 'Photos'},
      ],
    });

    expect(device.flows.single.filter, isNull);
    expect(device.flows.single.action, isNull);
    expect(device.flows.single.passReceivedFile, isFalse);
    expect(device.flows.single.rejectDuplicates, isFalse);
  });

  test('an icon outside the verification alphabet is dropped', () {
    expect(favoriteFlowIcon(1), isNull);
    final normalized = normalizeFavoriteFlows([
      const FavoriteFlow(name: '  Photos  ', directory: '  ', icon: 1, action: '  '),
      const FavoriteFlow(name: 'Docs', directory: r'D:\Docs'),
      const FavoriteFlow(name: 'Extra'),
      const FavoriteFlow(name: 'Fourth'),
    ]);

    expect(normalized, hasLength(3));
    expect(normalized.first.name, 'Photos');
    expect(normalized.first.directory, isNull);
    expect(normalized.first.icon, isNull);
    expect(normalized.first.filter, isNull);
    expect(normalized.first.action, isNull);
    expect(normalized.first.passReceivedFile, isFalse);
    expect(
      normalizeFavoriteFlows(const [FavoriteFlow(name: 'Photos', action: '  ', passReceivedFile: true)]).single.passReceivedFile,
      isFalse,
    );
    expect(
      normalizeFavoriteFlows(const [FavoriteFlow(name: 'Photos', action: r'C:\app.exe', passReceivedFile: true)]).single.passReceivedFile,
      isTrue,
    );
    expect(normalizeFavoriteFlows(const [FavoriteFlow(name: 'Photos', rejectDuplicates: true)]).single.rejectDuplicates, isTrue);
    expect(favoriteFlowsHaveNames(const [FavoriteFlow(name: '  ')]), isFalse);
    expect(
      favoriteFlowFiltersAreUnique(const [
        FavoriteFlow(name: 'Photos', filter: '  photo.jpg  '),
        FavoriteFlow(name: 'Docs', filter: 'photo.jpg'),
      ]),
      isFalse,
    );
    expect(
      favoriteFlowFiltersAreUnique(const [
        FavoriteFlow(name: 'Photos', filter: 'Photo.jpg'),
        FavoriteFlow(name: 'Docs', filter: 'photo.jpg'),
      ]),
      isTrue,
    );
  });

  test('only a file from a favorite that has flows asks for a choice', () {
    expect(favoriteAsksForFlow(isMessage: false, hasFlows: true), isTrue);
    expect(favoriteAsksForFlow(isMessage: true, hasFlows: true), isFalse);
    expect(favoriteAsksForFlow(isMessage: false, hasFlows: false), isFalse);
  });

  test('a flow folder is used only when it is set', () {
    expect(receiveFlowDirectory(null), isNull);
    expect(receiveFlowDirectory(const FavoriteFlow(name: 'Photos')), isNull);
    expect(receiveFlowDirectory(const FavoriteFlow(name: 'Photos', directory: '  ')), isNull);
    expect(receiveFlowDirectory(const FavoriteFlow(name: 'Photos', directory: r'C:\Photos')), r'C:\Photos');
  });

  test('quick save picks a flow only for one file whose name matches exactly', () {
    const photos = FavoriteFlow(name: 'Photos', directory: r'C:\Photos', filter: 'photo.jpg');
    const docs = FavoriteFlow(name: 'Docs', filter: 'docs/report.pdf');

    FavoriteFlow? match(List<String> names, {bool quickSave = true, bool isMessage = false}) {
      return receiveFlowForQuickSave(isMessage: isMessage, quickSave: quickSave, flows: [photos, docs], fileNames: names);
    }

    expect(match(const ['photo.jpg']), photos);
    expect(match(const ['Photo.jpg']), isNull);
    expect(match(const ['report.pdf']), isNull);
    expect(match(const ['docs/report.pdf']), docs);
    expect(match(const ['photo.jpg', 'photo.jpg']), isNull);
    expect(match(const ['photo.jpg'], quickSave: false), isNull);
    expect(match(const ['photo.jpg'], isMessage: true), isNull);
    expect(match(const []), isNull);
  });

  test('an action runs only for the finished session it belongs to', () {
    const target = r'C:\app.exe';
    expect(
      flowActionToRun(hasError: false, isMessage: false, sessionId: 'a', pendingSessionId: 'a', pendingAction: target),
      (action: target, passReceivedFile: false),
    );
    expect(
      flowActionToRun(
        hasError: false,
        isMessage: false,
        sessionId: 'a',
        pendingSessionId: 'a',
        pendingAction: target,
        pendingPassReceivedFile: true,
      ),
      (action: target, passReceivedFile: true),
    );
    expect(flowActionToRun(hasError: true, isMessage: false, sessionId: 'a', pendingSessionId: 'a', pendingAction: target), isNull);
    expect(flowActionToRun(hasError: false, isMessage: true, sessionId: 'a', pendingSessionId: 'a', pendingAction: target), isNull);
    expect(flowActionToRun(hasError: false, isMessage: false, sessionId: 'b', pendingSessionId: 'a', pendingAction: target), isNull);
    expect(flowActionToRun(hasError: false, isMessage: false, sessionId: 'a', pendingSessionId: 'a', pendingAction: '  '), isNull);

    resetPendingFlowAction();
    rememberReceiveFlowAction(sessionId: 'a', action: target, passReceivedFile: true);
    expect(takeFlowActionToRun(hasError: true, isMessage: false, sessionId: 'a'), isNull);
    expect(takeFlowActionToRun(hasError: false, isMessage: false, sessionId: 'a'), (action: target, passReceivedFile: true));
    expect(takeFlowActionToRun(hasError: false, isMessage: false, sessionId: 'a'), isNull);

    rememberReceiveFlowAction(sessionId: 'a', action: target);
    rememberReceiveFlowAction(sessionId: 'a', action: null);
    expect(takeFlowActionToRun(hasError: false, isMessage: false, sessionId: 'a'), isNull);
    resetPendingFlowAction();
  });

  test('only saved paths are handed to an action', () {
    expect(flowSavedFilePaths(const [null, '', r'C:\Photos\photo.jpg', r'D:\Docs\a.txt']), [r'C:\Photos\photo.jpg', r'D:\Docs\a.txt']);
    expect(flowSavedFilePaths(const [null]), isEmpty);
  });

  test('opening a received file uses its folder, not the settings default', () {
    final photo = p.join('Photos', 'photo.jpg');
    final doc = p.join('Docs', 'a.txt');
    final olderPath = p.join('Downloads', 'old.txt');

    expect(folderOfSavedFile(null), isNull);
    expect(folderOfSavedFile(''), isNull);
    expect(folderOfSavedFile('content://media/1'), isNull);
    expect(folderOfSavedFile(photo), p.dirname(photo));
    expect(folderOfSavedFiles([null, doc]), p.dirname(doc));
    expect(folderOfSavedFiles(const [null]), isNull);

    final message = _history(path: null, isMessage: true);
    final flowFile = _history(path: photo);
    final older = _history(path: olderPath);

    expect(latestReceivedFolder([message, flowFile, older]), p.dirname(photo));
    expect(latestReceivedFolder([message]), isNull);
  });

  test('a flow rejects an existing name only when its switch is on', () async {
    final dir = Directory.systemTemp.createTempSync('flow-dup');
    try {
      File(p.join(dir.path, 'photo.jpg')).writeAsStringSync('kept');
      Directory(p.join(dir.path, 'taken')).createSync();
      const blocking = FavoriteFlow(name: 'Photos', rejectDuplicates: true);
      const usual = FavoriteFlow(name: 'Photos');

      expect(
        await receiveFlowDuplicateName(flow: usual, sessionDirectory: dir.path, saveToGallery: false, fileNames: const ['photo.jpg']),
        isNull,
      );
      expect(
        await receiveFlowDuplicateName(flow: blocking, sessionDirectory: dir.path, saveToGallery: false, fileNames: const ['photo.jpg']),
        'photo.jpg',
      );
      expect(
        await receiveFlowDuplicateName(flow: blocking, sessionDirectory: dir.path, saveToGallery: false, fileNames: const ['other.jpg']),
        isNull,
      );
      expect(
        await receiveFlowDuplicateName(flow: blocking, sessionDirectory: dir.path, saveToGallery: true, fileNames: const ['photo.jpg']),
        isNull,
      );
      expect(
        await receiveFlowDuplicateName(
          flow: const FavoriteFlow(name: 'Photos', directory: 'content://tree', rejectDuplicates: true),
          sessionDirectory: dir.path,
          saveToGallery: false,
          fileNames: const ['photo.jpg'],
          contentNameTaken: (parentUri, name) async => parentUri == 'content://tree' && name == 'photo.jpg',
        ),
        'photo.jpg',
      );
      expect(
        await receiveFlowDuplicateName(
          flow: const FavoriteFlow(name: 'Photos', directory: 'content://tree', rejectDuplicates: true),
          sessionDirectory: dir.path,
          saveToGallery: false,
          fileNames: const ['other.jpg'],
          contentNameTaken: (parentUri, name) async => name == 'photo.jpg',
        ),
        isNull,
      );
      expect(
        await receiveFlowDuplicateName(
          flow: FavoriteFlow(name: 'Photos', directory: dir.path, rejectDuplicates: true),
          sessionDirectory: r'C:\Other',
          saveToGallery: false,
          fileNames: const ['taken', 'photo.jpg'],
        ),
        'taken',
      );

      final saved = FavoriteDevice(
        id: '1',
        fingerprint: 'fp',
        ip: '1.2.3.4',
        port: 1,
        alias: 'A',
        flows: const [blocking],
      );
      expect(FavoriteDevice.fromJson(saved.toJson()).flows.single.rejectDuplicates, isTrue);
    } finally {
      dir.deleteSync(recursive: true);
    }
  });
}

ReceiveHistoryEntry _history({String? path, bool isMessage = false}) {
  return ReceiveHistoryEntry(
    id: '1',
    fileName: isMessage ? 'hello' : 'photo.jpg',
    fileType: isMessage ? FileType.text : FileType.image,
    path: path,
    savedToGallery: false,
    isMessage: isMessage,
    fileSize: 1,
    senderAlias: 'A',
    timestamp: DateTime.utc(2026),
  );
}
