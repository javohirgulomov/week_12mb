
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../lib/cubit/people_cubit.dart';
import '../lib/data/people_api.dart';

void main() {
  final fixture = File('test/fixtures/people.json')
      .readAsStringSync();

  group('PeopleCubit tests', () {
    blocTest<PeopleCubit, PeopleState>(
      'load emits loading and loaded states',
      build: () {
        final client = MockClient((request) async {
          return http.Response(
            jsonEncode(jsonDecode(fixture)),
            200,
          );
        });

        return PeopleCubit(PeopleApi(client: client));
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<PeopleLoading>(),
        isA<PeopleLoaded>(),
      ],
    );
  });
}
