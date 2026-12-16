import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../themes/theme_provider.dart';
import '../../themes/theme_mode_enum.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          ...AppThemeMode.values.map((mode) => _ThemeOptionTile(
                mode: mode,
                isSelected: currentTheme == mode,
                onTap: () => ref.read(themeProvider.notifier).setTheme(mode),
              )),
          const Divider(height: 32),
          Text('About', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Album Player'),
            subtitle: const Text('v1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Open Source'),
            subtitle: const Text('Built with Flutter'),
          ),
        ],
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  final AppThemeMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeOptionTile({
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isSelected ? theme.colorScheme.primary.withOpacity(0.08) : null,
      child: ListTile(
        leading: Icon(
          isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: isSelected ? theme.colorScheme.primary : null,
        ),
        title: Text(mode.label, style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        )),
        subtitle: Text(mode.description, style: theme.textTheme.bodyMedium),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
