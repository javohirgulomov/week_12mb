
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_cubit.dart' show FavouritesLoaded;
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editNote(String uuid) async {
    final cubit = context.read<FavouritesCubit>();
    final note = await cubit.getNote(uuid);

    if (!mounted) return;

    final controller = TextEditingController(text: note);

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Favourite note'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            maxLength: 200,
            decoration: const InputDecoration(
              hintText: 'Write a short note...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null) {
      await cubit.updateNote(uuid, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search favourites...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<FavouritesCubit>().load();
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                context.read<FavouritesCubit>().load(
                  searchText: value.trim(),
                );
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) {
                if (state is FavouritesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is FavouritesLoaded) {
                  if (state.people.isEmpty) {
                    return const Center(
                      child: Text('No favourites found'),
                    );
                  }

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Total favourites: ${state.count}',
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.people.length,
                          itemBuilder: (context, index) {
                            final person = state.people[index];

                            return Dismissible(
                              key: ValueKey(person.uuid),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              onDismissed: (_) {
                                context.read<FavouritesCubit>().remove(
                                  person.uuid,
                                );
                              },
                              child: Column(
                                children: [
                                  PersonTile(
                                    person: person,
                                    isFavourite: true,
                                    onFavouriteTap: () {
                                      context.read<FavouritesCubit>().toggle(
                                        person,
                                      );
                                    },
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PersonDetailsScreen(
                                            person: person,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _editNote(person.uuid),
                                      icon: const Icon(Icons.edit_note),
                                      label: const Text('Edit note'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
