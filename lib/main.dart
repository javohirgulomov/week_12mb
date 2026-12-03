
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/favourites_screen.dart';
import 'screens/people_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final settingsStore = SettingsStore(prefs);
  final favouritesDb = await FavouritesDb.open();

  runApp(PeopleBookApp(
    settingsStore: settingsStore,
    favouritesDb: favouritesDb,
  ));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settingsStore,
    required this.favouritesDb,
  });

  final SettingsStore settingsStore;
  final FavouritesDb favouritesDb;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => PeopleApi()),
        RepositoryProvider.value(value: settingsStore),
        RepositoryProvider.value(value: favouritesDb),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => SettingsCubit(settingsStore),
          ),
          BlocProvider(
            create: (context) => PeopleCubit(
              context.read<PeopleApi>(),
              settingsStore,
            )..load(),
          ),
          BlocProvider(
            create: (_) => FavouritesCubit(favouritesDb)..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          builder: (context, settings) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'People Book',
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.indigo,
                ),
                useMaterial3: true,
              ),
              darkTheme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: Colors.indigo,
                  brightness: Brightness.dark,
                ),
                useMaterial3: true,
              ),
              themeMode: settings.darkMode
                  ? ThemeMode.dark
                  : ThemeMode.light,
              home: const PeopleScreen(),
              routes: {
                '/favourites': (_) => const FavouritesScreen(),
                '/settings': (_) => const SettingsScreen(),
              },
            );
          },
        ),
      ),
    );
  }
}
