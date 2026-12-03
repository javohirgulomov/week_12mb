import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<String> _nationalities = [
    'AU',
    'BR',
    'CA',
    'CH',
    'DE',
    'DK',
    'ES',
    'FR',
    'GB',
    'IE',
    'IR',
    'NO',
    'NL',
    'NZ',
    'TR',
    'US',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) {
          final cubit = context.read<SettingsCubit>();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                subtitle: const Text('Use a dark app theme'),
                value: settings.darkMode,
                onChanged: cubit.changeDarkMode,
              ),
              const Divider(),
              const ListTile(
                title: Text('People per page'),
                subtitle: Text('Choose how many people to load'),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 20, label: Text('20')),
                  ButtonSegment(value: 50, label: Text('50')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (selection) {
                  cubit.changePageSize(selection.first);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Filter by nationality',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _nationalities.map((code) {
                  final selected = settings.nationalities.contains(code);

                  return FilterChip(
                    label: Text(code),
                    selected: selected,
                    onSelected: (value) {
                      final updated = [...settings.nationalities];

                      if (value) {
                        updated.add(code);
                      } else {
                        updated.remove(code);
                      }

                      cubit.changeNationalities(updated);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => cubit.reset(),
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
              ),
            ],
          );
        },
      ),
    );
  }
}