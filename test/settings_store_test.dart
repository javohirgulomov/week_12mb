import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:people_book/data/settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('empty store returns default settings', () async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    expect(store.darkMode, false);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);

    final seed = await store.getSeed();
    expect(seed, isNotEmpty);
  });

  test('settings are saved and read back', () async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    await store.setDarkMode(true);
    await store.setPageSize(50);
    await store.setNationalities(['US', 'GB']);

    final secondPrefs = await SharedPreferences.getInstance();
    final secondStore = SettingsStore(secondPrefs);

    expect(secondStore.darkMode, true);
    expect(secondStore.pageSize, 50);
    expect(secondStore.nationalities, ['US', 'GB']);
  });
}