
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:people_book/data/favourites_db.dart';
import 'package:people_book/models/person.dart';

Person makePerson(String uuid, String firstName) {
  return Person(
    uuid: uuid,
    firstName: firstName,
    lastName: 'Test',
    email: '$uuid@example.com',
    phone: '123456789',
    city: 'Tashkent',
    country: 'Uzbekistan',
    postcode: '100000',
    nat: 'UZ',
    age: 25,
    thumbnail: 'https://example.com/thumb.jpg',
    picture: 'https://example.com/photo.jpg',
    birthday: DateTime(2001, 1, 1),
    latitude: 41.2995,
    longitude: 69.2401,
    idValue: null,
  );
}

void main() {
  late FavouritesDb db;

  setUpAll(() {
    sqfliteFfiInit();
  });

  setUp(() async {
    db = await FavouritesDb.open(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('adds people, sorts newest first, and avoids duplicates', () async {
    final first = makePerson('person-1', 'Ali');
    final second = makePerson('person-2', 'John');

    await db.add(first, savedAt: 100);
    await db.add(second, savedAt: 200);

    var people = await db.all();

    expect(people.length, 2);
    expect(people.first.uuid, 'person-2');
    expect(await db.count(), 2);

    await db.add(first, savedAt: 300);

    people = await db.all();

    expect(people.length, 2);
    expect(people.first.uuid, 'person-1');
    expect(await db.count(), 2);
  });

  test('removes a favourite', () async {
    final person = makePerson('person-3', 'Sara');

    await db.add(person);

    expect(await db.isFavourite('person-3'), true);

    await db.remove('person-3');

    expect(await db.isFavourite('person-3'), false);
    expect(await db.count(), 0);
  });
}
