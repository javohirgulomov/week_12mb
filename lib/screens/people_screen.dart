
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../widgets/person_tile.dart';
import 'person_details_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsCubit, Settings>(
      listener: (context, settings) {
        context.read<PeopleCubit>().load();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('People Book'),
          actions: [
            IconButton(
              icon: const Icon(Icons.favorite),
              onPressed: () {
                Navigator.pushNamed(context, '/favourites');
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                Navigator.pushNamed(context, '/settings');
              },
            ),
          ],
        ),
        body: BlocBuilder<PeopleCubit, PeopleState>(
          builder: (context, state) {
            if (state is PeopleLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is PeopleError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        context.read<PeopleCubit>().load(
                          seed: state.seed,
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (state is PeopleLoaded) {
              return BlocBuilder<FavouritesCubit, FavouritesState>(
                builder: (context, favouriteState) {
                  final favouriteIds = favouriteState is FavouritesLoaded
                      ? favouriteState.uuids
                      : <String>{};

                  return RefreshIndicator(
                    onRefresh: () {
                      return context.read<PeopleCubit>().refresh();
                    },
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: state.people.length + 1,
                      itemBuilder: (context, index) {
                        if (index == state.people.length) {
                          return Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                if (state.loadingMore)
                                  const CircularProgressIndicator()
                                else
                                  ElevatedButton(
                                    onPressed: () {
                                      context.read<PeopleCubit>().loadMore();
                                    },
                                    child: const Text('Load more'),
                                  ),
                                const SizedBox(height: 8),
                                Text('${state.people.length} people shown'),
                              ],
                            ),
                          );
                        }

                        final person = state.people[index];

                        return PersonTile(
                          person: person,
                          isFavourite: favouriteIds.contains(person.uuid),
                          onFavouriteTap: () {
                            context.read<FavouritesCubit>().toggle(person);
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
                        );
                      },
                    ),
                  );
                },
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
