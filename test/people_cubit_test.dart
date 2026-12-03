import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final settingsStore = SettingsStore(prefs);

  final fixture = File('test/fixtures/people.json').readAsStringSync();

  blocTest<PeopleCubit, PeopleState>(
    'loads people successfully',
    build: () {
      final client = MockClient((request) async {
        return http.Response(fixture, 200);
      });

      final api = PeopleApi(client: client);
      return PeopleCubit(api, settingsStore);
    },
    act: (cubit) => cubit.load(seed: 'lab12'),
    expect: () => [
      isA<PeopleLoading>(),
      isA<PeopleLoaded>(),
    ],
  );
}