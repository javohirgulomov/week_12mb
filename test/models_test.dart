
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../lib/models/person.dart';
import '../lib/models/people_page.dart';

void main() {
  group('Person model tests', () {
    test('parses people from JSON fixture', () {
      final file = File('test/fixtures/people.json');
      final json = jsonDecode(file.readAsStringSync())
          as Map<String, dynamic>;

      final page = PeoplePage.fromJson(json);

      expect(page.people.length, 3);
      expect(page.people.first, isA<Person>());
      expect(page.seed, 'lab12');
      expect(page.page, 1);
      expect(page.people.first.fullName, isNotEmpty);
    });

    test('handles numeric postcode and null ID', () {
      final json = <String, dynamic>{
        'name': {
          'first': 'John',
          'last': 'Smith',
        },
        'location': {
          'city': 'London',
          'country': 'United Kingdom',
          'postcode': 12345,
          'coordinates': {
            'latitude': '-69.8246',
            'longitude': '134.8719',
          },
        },
        'picture': {
          'thumbnail': 'https://example.com/thumb.jpg',
          'large': 'https://example.com/large.jpg',
        },
        'login': {
          'uuid': 'test-uuid',
        },
        'dob': {
          'date': '1995-05-15T10:00:00.000Z',
          'age': 31,
        },
        'email': 'john@example.com',
        'phone': '123456789',
        'nat': 'GB',
        'id': {
          'value': null,
        },
      };

      final person = Person.fromJson(json);

      expect(person.postcode, '12345');
      expect(person.idValue, isNull);
      expect(person.latitude, -69.8246);
      expect(person.longitude, 134.8719);
      expect(person.fullName, 'John Smith');
    });
  });
}
