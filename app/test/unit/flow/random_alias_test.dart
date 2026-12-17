import 'package:localsend_app/flow/alias/random_alias.dart';
import 'package:localsend_app/util/alias_generator.dart';
import 'package:test/test.dart';

void main() {
  test('word lists are unique and larger than the upstream adjective-fruit set', () {
    expect(aliasModifiers.toSet(), hasLength(aliasModifiers.length));
    expect(aliasNouns.toSet(), hasLength(aliasNouns.length));
    expect(aliasModifiers.toSet().intersection(aliasNouns.toSet()), isEmpty);
    expect(aliasModifiers.length * aliasNouns.length, greaterThan(38 * 26));
  });

  test('generateFlowAlias joins the chosen modifier and noun', () {
    expect(
      generateFlowAlias(nextInt: (max) => max - 1),
      '${aliasModifiers.last} ${aliasNouns.last}',
    );
    expect(
      generateFlowAlias(nextInt: (max) => 0),
      '${aliasModifiers.first} ${aliasNouns.first}',
    );
  });

  test('generateRandomAlias stays on the English lists', () {
    final alias = generateRandomAlias();
    final parts = alias.split(' ');

    expect(parts, hasLength(2));
    expect(aliasModifiers, contains(parts[0]));
    expect(aliasNouns, contains(parts[1]));
  });
}
