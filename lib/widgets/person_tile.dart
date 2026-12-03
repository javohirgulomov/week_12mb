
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
      leading: ClipOval(
        child: Image.network(
          person.thumbnail,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const CircleAvatar(
              radius: 28,
              child: Icon(Icons.person),
            );
          },
        ),
      ),
      title: Text(person.fullName),
      subtitle: Text(
        '${person.city}, ${person.country} · ${person.nat}',
      ),
    );
  }
}
