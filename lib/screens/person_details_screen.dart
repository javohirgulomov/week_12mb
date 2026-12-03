
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class PersonDetailsScreen extends StatelessWidget {
  const PersonDetailsScreen({
    super.key,
    required this.person,
  });

  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        final isFavourite = state is FavouritesLoaded &&
            state.uuids.contains(person.uuid);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Person details'),
            actions: [
              IconButton(
                icon: Icon(
                  isFavourite ? Icons.star : Icons.star_border,
                  color: isFavourite ? Colors.amber : null,
                ),
                onPressed: () {
                  context.read<FavouritesCubit>().toggle(person);
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 65,
                  backgroundImage: NetworkImage(person.picture),
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  person.fullName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 24),
              _detail('Email', person.email),
              _detail('Phone', person.phone),
              _detail('City', person.city),
              _detail('Country', person.country),
              _detail('Postcode', person.postcode),
              _detail('Nationality', person.nat),
              _detail('Age', person.age.toString()),
              _detail('Birthday', person.birthday.toLocal().toString().split(' ')[0]),
              _detail('Latitude', person.latitude.toString()),
              _detail('Longitude', person.longitude.toString()),
              _detail('ID value', person.idValue ?? 'Not available'),
            ],
          ),
        );
      },
    );
  }

  Widget _detail(String label, String value) {
    return ListTile(
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
