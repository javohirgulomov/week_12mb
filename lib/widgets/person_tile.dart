
import 'package:flutter/material.dart';

import '../models/person.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.onTap,
  });

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 28,
        backgroundImage: NetworkImage(person.thumbnail),
        onBackgroundImageError: (_, __) {},
        child: const Icon(Icons.person),
      ),
      title: Text(
        person.fullName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}',
      ),
    );
  }
}
