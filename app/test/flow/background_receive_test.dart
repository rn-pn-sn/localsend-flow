import 'package:localsend_app/flow/favorites/flow_labels.dart';
import 'package:localsend_app/flow/receive/background_receive.dart';
import 'package:localsend_app/flow/receive/background_receive_choice.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:test/test.dart';

void main() {
  test('background receive stays on the usual path unless the app is in the background', () {
    expect(
      backgroundReceiveChoice(enabled: false, inBackground: true, isFavorite: true, quickSave: true, duplicate: false),
      BackgroundReceiveChoice.usual,
    );
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: false, isFavorite: true, quickSave: true, duplicate: false),
      BackgroundReceiveChoice.usual,
    );
  });

  test('a favorite whose quick save matched is accepted silently', () {
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: true, isFavorite: true, quickSave: true, duplicate: false),
      BackgroundReceiveChoice.silent,
    );
  });

  test('a favorite with flows that do not match still asks', () {
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: true, isFavorite: true, quickSave: false, duplicate: false),
      BackgroundReceiveChoice.ask,
    );
  });

  test('global quick save does not accept someone who is not a favorite', () {
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: true, isFavorite: false, quickSave: true, duplicate: false),
      BackgroundReceiveChoice.ask,
    );
  });

  test('a duplicate name is declined instead of asking', () {
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: true, isFavorite: true, quickSave: true, duplicate: true),
      BackgroundReceiveChoice.declineDuplicate,
    );
    expect(
      backgroundReceiveChoice(enabled: true, inBackground: false, isFavorite: true, quickSave: true, duplicate: true),
      BackgroundReceiveChoice.usual,
    );
  });

  test('the listening notice says the app is active and can be opened', () {
    expect(flowLabelsEn.backgroundActive, 'LocalFlow is active');
    expect(flowLabelsEn.backgroundOpenHint, 'Tap the notification to open it');
    expect(flowLabelsFor(AppLocale.ru).backgroundActive, 'LocalFlow активен');
    expect(flowLabelsFor(AppLocale.ru).backgroundOpenHint, 'Нажмите уведомление, чтобы открыть его');
  });

  test('a notification label uses the file name, the message, or a count', () {
    expect(backgroundFileLabel(isMessage: false, message: null, names: const ['a.jpg']), 'a.jpg');
    expect(backgroundFileLabel(isMessage: true, message: 'hello', names: const []), 'hello');
    expect(backgroundFileLabel(isMessage: false, message: null, names: const ['a.jpg', 'b.jpg']), flowLabels.backgroundFiles(count: 2));
  });

  test('every locale translates the background receive phrases', () {
    for (final locale in AppLocale.values) {
      final labels = flowLabelsFor(locale);
      expect(labels.backgroundReceive, isNotEmpty, reason: locale.name);
      expect(
        labels.backgroundIncoming(sender: 'Ann', name: 'note.txt'),
        contains('Ann'),
        reason: locale.name,
      );
      expect(
        labels.backgroundIncoming(sender: 'Ann', name: 'note.txt'),
        contains('note.txt'),
        reason: locale.name,
      );
      expect(labels.backgroundReceived(name: 'note.txt'), contains('note.txt'), reason: locale.name);
      expect(labels.backgroundFiles(count: 3), contains('3'), reason: locale.name);
      if (locale == AppLocale.en || locale == AppLocale.enIn) {
        continue;
      }
      expect(labels.backgroundReceive, isNot(flowLabelsEn.backgroundReceive), reason: locale.name);
      expect(labels.backgroundReceiveDescription, isNot(flowLabelsEn.backgroundReceiveDescription), reason: locale.name);
      expect(labels.backgroundListening, isNot(flowLabelsEn.backgroundListening), reason: locale.name);
      expect(labels.backgroundActive, isNot(flowLabelsEn.backgroundActive), reason: locale.name);
      expect(labels.backgroundOpenHint, isNot(flowLabelsEn.backgroundOpenHint), reason: locale.name);
      expect(labels.actionFailed, isNot(flowLabelsEn.actionFailed), reason: locale.name);
      expect(
        labels.duplicateBlocked(name: 'x'),
        isNot(flowLabelsEn.duplicateBlocked(name: 'x')),
        reason: locale.name,
      );
    }
  });
}
