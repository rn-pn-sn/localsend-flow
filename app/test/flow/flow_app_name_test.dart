import 'package:localsend_app/flow/brand/flow_app_name.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/util/i18n.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() async {
    await initI18n();
  });

  test('en and ru use LocalFlow and leave an ordinary string alone', () {
    LocaleSettings.setLocaleSync(AppLocale.en);
    expect(t.appName, flowAppName);
    expect(t.aboutPage.title, contains(flowAppName));
    expect(t.general.accept, 'Accept');

    LocaleSettings.setLocaleSync(AppLocale.ru);
    expect(t.appName, flowAppName);
    expect(t.aboutPage.title, contains(flowAppName));
    expect(t.general.accept, 'Принять');
  });

  test('a translated app name is still LocalFlow', () {
    LocaleSettings.setLocaleSync(AppLocale.hi);
    expect(t.appName, flowAppName);
  });
}
