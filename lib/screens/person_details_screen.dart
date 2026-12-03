
import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({
    super.key,
    required this.person,
  });

  final Person person;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 65,
              backgroundImage: NetworkImage(person.picture),
              onBackgroundImageError: (_, __) {},
              child: const Icon(Icons.person, size: 50),
            ),
            const SizedBox(height: 16),
            Text(
              person.fullName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            _detail(Icons.email, person.email),
            _detail(Icons.phone, person.phone),
            _detail(
              Icons.location_on,
              '${person.city}, ${person.country}',
            ),
            _detail(
              Icons.flag,
              'Nationality: ${person.nat}',
            ),
            _detail(
              Icons.cake,
              'Birthday: ${person.birthday.toLocal().toString().split(' ')[0]}',
            ),
            _detail(
              Icons.person,
              'Age: ${person.age}',
            ),
            _detail(
              Icons.pin_drop,
              'Postcode: ${person.postcode}',
            ),
            _detail(
              Icons.map,
              'Latitude: ${person.latitude}',
            ),
            _detail(
              Icons.map,
              'Longitude: ${person.longitude}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(value),
    );
  }
}
