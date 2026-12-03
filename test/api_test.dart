
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../lib/data/people_api.dart';

void main() {
  group('PeopleApi tests', () {
    test('throws ApiException when API returns an error', () async {
      final client = MockClient((request) async {
        return http.Response(
          '{"error": "down"}',
          200,
        );
      });

      final api = PeopleApi(client: client);

      expect(
        () => api.getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );

      client.close();
    });
  });
}
