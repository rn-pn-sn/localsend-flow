import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/flow/about/flow_about_description.dart';
import 'package:localsend_app/flow/about/flow_about_labels.dart';
import 'package:localsend_app/gen/strings.g.dart';

void main() {
  test('about description is translated for every locale', () {
    expect(flowAboutDescriptionFor(AppLocale.en), flowAboutDescriptionEn);
    expect(flowAboutDescriptionFor(AppLocale.enIn), flowAboutDescriptionEn);

    for (final locale in AppLocale.values) {
      final text = flowAboutDescriptionFor(locale);
      expect(text, contains('LocalFlow'), reason: '$locale');
      expect(text, contains('LocalSend'), reason: '$locale');
      final parts = text.split('\n\n');
      expect(parts, hasLength(3), reason: '$locale');
      expect(parts[1], isNot(contains('iOS')), reason: '$locale');
      expect(parts[2], contains('iOS'), reason: '$locale');
      expect(parts[2], contains('LocalSend'), reason: '$locale');
      if (locale != AppLocale.en && locale != AppLocale.enIn) {
        expect(text, isNot(flowAboutDescriptionEn), reason: '$locale');
      }
    }
  });

  test('about headings and the contribution note are translated for every locale', () {
    expect(flowAboutLabelsFor(AppLocale.en), flowAboutLabelsEn);
    expect(flowAboutLabelsFor(AppLocale.enIn), flowAboutLabelsEn);
    expect(flowAboutLabelsFor(AppLocale.ru).maintainer, 'Смотритель LocalFlow');
    expect(flowAboutLabelsFor(AppLocale.ru).author, 'Автор LocalSend');

    for (final locale in AppLocale.values) {
      final labels = flowAboutLabelsFor(locale);
      expect(labels.maintainer, contains('LocalFlow'), reason: '$locale');
      expect(labels.author, contains('LocalSend'), reason: '$locale');
      expect(labels.contribution, contains('LocalSend'), reason: '$locale');
      if (locale != AppLocale.en && locale != AppLocale.enIn) {
        expect(labels.maintainer, isNot(flowAboutLabelsEn.maintainer), reason: '$locale');
        expect(labels.author, isNot(flowAboutLabelsEn.author), reason: '$locale');
        expect(labels.contribution, isNot(flowAboutLabelsEn.contribution), reason: '$locale');
      }
    }
  });
}
