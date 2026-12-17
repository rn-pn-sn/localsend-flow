import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/flow/font/flow_font.dart';
import 'package:localsend_app/flow/font/system_font_families.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';

void main() {
  test('applyFlowFont keeps the previous family as the first fallback', () {
    final base = ThemeData(useMaterial3: true, fontFamily: 'Noto Sans');
    final themed = applyFlowFont(base, 'Segoe UI Variable Display');

    expect(themed.textTheme.bodyMedium?.fontFamily, 'Segoe UI Variable Display');
    expect(themed.textTheme.bodyMedium?.fontFamilyFallback?.first, 'Noto Sans');
    expect(themed.textTheme.titleLarge?.fontFamily, 'Segoe UI Variable Display');
    expect(themed.primaryTextTheme.labelLarge?.fontFamily, 'Segoe UI Variable Display');
    expect(themed.primaryTextTheme.labelLarge?.fontFamilyFallback, contains('Noto Sans'));
  });

  test('applyFlowFont leaves the theme unchanged when no family is chosen', () {
    final base = ThemeData(useMaterial3: true, fontFamily: 'Noto Sans');

    expect(applyFlowFont(base, null).textTheme.bodyMedium?.fontFamily, 'Noto Sans');
    expect(applyFlowFont(base, '').textTheme.bodyMedium?.fontFamily, 'Noto Sans');
    expect(applyFlowFont(base, '   ').textTheme.bodyMedium?.fontFamily, 'Noto Sans');
  });

  test('applyFlowFont does not repeat the chosen family in the fallback', () {
    final base = ThemeData(useMaterial3: true, fontFamily: 'Noto Sans');
    final themed = applyFlowFont(base, 'Noto Sans');

    expect(themed.textTheme.bodyMedium?.fontFamily, 'Noto Sans');
    expect(themed.textTheme.bodyMedium?.fontFamilyFallback ?? const <String>[], isNot(contains('Noto Sans')));
  });

  test('getTheme applies the chosen font on LocalSend and Yaru', () {
    for (final mode in [ColorMode.localsend, ColorMode.yaru]) {
      final plain = getTheme(mode, Colors.teal, Brightness.light, null, isTv: false);
      final theme = getTheme(mode, Colors.teal, Brightness.light, null, isTv: false, flowFontFamily: 'LocalFont');
      final previous = plain.textTheme.bodyMedium?.fontFamily;

      expect(theme.textTheme.bodyMedium?.fontFamily, 'LocalFont');
      expect(theme.primaryTextTheme.bodyMedium?.fontFamily, 'LocalFont');
      if (previous != null && previous != 'LocalFont') {
        expect(theme.textTheme.bodyMedium?.fontFamilyFallback, contains(previous));
      }
    }
  });

  test('system row previews the locale fallback while a font is chosen', () {
    final base = ThemeData(useMaterial3: true, fontFamily: 'Noto Sans');
    final themed = applyFlowFont(base, 'Segoe UI');

    expect(systemFontPreviewFamily(themed.textTheme.bodyMedium, 'Segoe UI'), 'Noto Sans');
    expect(systemFontPreviewFamily(base.textTheme.bodyMedium, null), isNull);
  });

  test('font listing parses Windows names and fc-list families', () {
    expect(parseFontFamilyListing('Segoe UI\r\nArial\r\n\r\nSegoe UI\r\n'), ['Arial', 'Segoe UI']);
    expect(parseFontFamilyListing(r'C:\Windows\Fonts\arial.ttf: Arial'), ['Arial']);
    expect(
      parseFontFamilyListing(
        '/usr/share/fonts/dejavu/DejaVuSans.ttf: DejaVu Sans:style=Book\n'
        '/usr/share/fonts/noto/NotoSansCJK.ttc: Noto Sans CJK JP, Noto Sans CJK KR\n',
      ),
      ['DejaVu Sans', 'Noto Sans CJK JP', 'Noto Sans CJK KR'],
    );
    expect(parseFontFamilyListing(''), isEmpty);
    expect(parseFontFamilyListing('\n  \n'), isEmpty);
  });

  test('Android font config keeps named families and aliases', () {
    const xml = '''
<familyset>
  <!-- <family name="commented"> -->
  <family name="sans-serif">
    <font weight="400" style="normal">Roboto-Regular.ttf</font>
  </family>
  <family>
    <font weight="400" style="normal">NotoSans-Regular.ttf</font>
  </family>
  <family lang="und-Zsye">
    <font>NotoColorEmoji.ttf</font>
  </family>
  <alias name="sans-serif-thin" to="sans-serif" weight="100" />
  <family customizationType="new-named-family" name="google-sans">
    <font>GoogleSans-Regular.ttf</font>
  </family>
  <include file="/product/etc/fonts_customization.xml" />
</familyset>
''';

    final config = parseAndroidFontConfig(xml);

    expect(config.families, ['google-sans', 'sans-serif', 'sans-serif-thin']);
    expect(config.families, isNot(contains('commented')));
    expect(config.includes, ['/product/etc/fonts_customization.xml']);
    expect(config.files, contains('roboto-regular.ttf'));
    expect(config.files, contains('notosans-regular.ttf'));
    expect(config.files, isNot(contains('ntype82-regular.otf')));
  });

  test('OpenType name table prefers the typographic family', () {
    expect(readOpenTypeFamilyName(_fontWithFamily('NType82')), 'NType82');
    expect(readOpenTypeFamilyName(Uint8List(4)), isNull);
  });

  test('macOS profiler reads family names from JSON and from text', () {
    expect(
      parseMacSystemProfilerFonts('{"SPFontsDataType":[{"typefaces":[{"family":"Helvetica"},{"family":"Arial"}]}]}'),
      ['Arial', 'Helvetica'],
    );
    expect(parseMacSystemProfilerFonts('Family: Menlo\nFull Name: Menlo Regular\nFamily: Arial\n'), ['Arial', 'Menlo']);
    expect(parseMacSystemProfilerFonts(''), isEmpty);
    expect(parseMacSystemProfilerFonts('{'), isEmpty);
  });

  test('font list output decodes UTF-8 and UTF-16 LE', () {
    expect(decodeFontListOutput(utf8.encode('Arial\n')), 'Arial\n');
    expect(decodeFontListOutput(_utf16Le('Yu Gothic UI')), 'Yu Gothic UI');
    expect(decodeFontListOutput([0xFF, 0xFE, ..._utf16Le('Arial')]), 'Arial');
  });
}

Uint8List _fontWithFamily(String family) {
  final encoded = _utf16Be(family);
  final nameTable = <int>[
    ..._be16(0),
    ..._be16(1),
    ..._be16(18),
    ..._be16(3),
    ..._be16(1),
    ..._be16(0x409),
    ..._be16(16),
    ..._be16(encoded.length),
    ..._be16(0),
    ...encoded,
  ];
  return Uint8List.fromList([
    ..._be32(0x00010000),
    ..._be16(1),
    ..._be16(0),
    ..._be16(0),
    ..._be16(0),
    ..._be32(0x6E616D65),
    ..._be32(0),
    ..._be32(28),
    ..._be32(nameTable.length),
    ...nameTable,
  ]);
}

List<int> _be16(int value) => [(value >> 8) & 0xff, value & 0xff];

List<int> _be32(int value) => [..._be16(value >> 16), ..._be16(value & 0xffff)];

List<int> _utf16Be(String value) {
  final bytes = <int>[];
  for (final unit in value.codeUnits) {
    bytes.addAll(_be16(unit));
  }
  return bytes;
}

List<int> _utf16Le(String value) {
  final bytes = <int>[];
  for (final unit in value.codeUnits) {
    bytes
      ..add(unit & 0xff)
      ..add(unit >> 8);
  }
  return bytes;
}
