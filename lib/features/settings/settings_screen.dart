import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../themes/theme_provider.dart';
import '../../themes/theme_mode_enum.dart';
import '../../core/services/blacklist_service.dart';
import '../../core/audio/metadata_parser.dart';
import '../library/library_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('外观', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          ...AppThemeMode.values.map((mode) => _ThemeOptionTile(
                mode: mode, isSelected: currentTheme == mode,
                onTap: () => ref.read(themeProvider.notifier).setTheme(mode))),
          const Divider(height: 32),
          Text('音乐库', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.block),
            title: const Text('已屏蔽专辑'),
            subtitle: const Text('管理被隐藏的专辑'),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const _BlacklistManageScreen())),
          ),
          const Divider(height: 32),
          Text('关于', style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1.5)),
          const SizedBox(height: 8),
          ListTile(leading: const Icon(Icons.info_outline),
            title: const Text('Albumify'), subtitle: const Text('v2.4.1')),
          ListTile(leading: const Icon(Icons.code),
            title: const Text('开源项目'), subtitle: const Text('基于 Flutter 构建')),
        ],
      ),
    );
  }
}

class _BlacklistManageScreen extends ConsumerStatefulWidget {
  const _BlacklistManageScreen();

  @override
  ConsumerState<_BlacklistManageScreen> createState() => _BlacklistManageScreenState();
}

class _BlacklistManageScreenState extends ConsumerState<_BlacklistManageScreen> {
  Set<String> _blocked = {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = ref.read(blacklistProvider);
    // Force reload by accessing blockedIds after ensuring loaded
    await service.isBlocked('__init__');
    setState(() {
      _blocked = service.blockedIds;
      _loaded = true;
    });
  }

  Future<void> _unblock(String albumId) async {
    await ref.read(blacklistProvider).unblock(albumId);
    await _load();
    final blacklist = ref.read(blacklistProvider).blockedIds;
    ref.read(scanningProvider.notifier).state = true;
    final albums = await MusicScanner.scanLibrary(blacklist: blacklist);
    ref.read(albumsProvider.notifier).state = albums;
    ref.read(scanningProvider.notifier).state = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('已屏蔽专辑')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _blocked.isEmpty
              ? Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.check_circle_outline, size: 64,
                        color: theme.colorScheme.onSurface.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    Text('没有已屏蔽的专辑', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('在专辑详情页点击右上角屏蔽按钮可隐藏专辑',
                        style: theme.textTheme.bodyMedium),
                  ]))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: _blocked.length,
                  itemBuilder: (_, i) {
                    final albumId = _blocked.elementAt(i);
                    return ListTile(
                      leading: const Icon(Icons.block, color: Colors.grey),
                      title: Text(albumId),
                      trailing: TextButton(
                        onPressed: () => _confirmUnblock(context, albumId),
                        child: const Text('恢复'),
                      ),
                    );
                  },
                ),
    );
  }

  void _confirmUnblock(BuildContext context, String albumId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('恢复专辑'),
        content: Text('确定要恢复「$albumId」吗？\n\n恢复后该专辑将在下次扫描时重新出现在音乐库中。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              _unblock(albumId);
            },
            child: const Text('恢复'),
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

  const _ThemeOptionTile({required this.mode, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: isSelected ? theme.colorScheme.primary.withOpacity(0.08) : null,
      child: ListTile(
        leading: Icon(isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: isSelected ? theme.colorScheme.primary : null),
        title: Text(mode.label, style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400)),
        subtitle: Text(mode.description, style: theme.textTheme.bodyMedium),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
