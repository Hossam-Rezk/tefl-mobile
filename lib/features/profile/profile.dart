import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

final profileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  ref.watch(authStateProvider);
  final uid = currentUserId;
  if (uid == null) return null;
  return withRetry(() => db.from('profiles').select().eq('id', uid).single());
});

final notificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return withRetry(() => db.from('notifications').select().order('created_at', ascending: false).limit(50));
});

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  int? _area;
  String? _loadedFor;
  bool _busy = false;

  void _fill(Map<String, dynamic> p) {
    if (_loadedFor == p['id']) return;
    _loadedFor = p['id'] as String;
    _name.text = (p['full_name'] ?? '') as String;
    _phone.text = (p['phone'] ?? '') as String;
    _area = p['home_area_id'] as int?;
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await db.from('profiles').update({
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        'home_area_id': _area,
      }).eq('id', currentUserId!);
      ref.invalidate(profileProvider);
      if (mounted) context.toast(context.l.saved);
    } catch (_) {
      if (mounted) context.toast(context.l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await db.auth.signOut();
    ref.read(selectedChildIdProvider.notifier).state = null;
    await AppCache.remove('children');
    await AppCache.remove('favorites');
  }

  Future<void> _export() async {
    final success = context.l.exported;
    final failure = context.l.genericError;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final data = {
        'profile': await db.from('profiles').select().eq('id', currentUserId!).single(),
        'children': await db.from('children').select(),
        'favorites': await db.from('favorites').select(),
      };
      await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
      messenger.showSnackBar(SnackBar(content: Text(success)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  Future<void> _deleteAccount() async {
    final l = context.l;
    final failure = l.genericError;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.deleteAccount),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error), child: Text(l.delete)),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await db.rpc('delete_my_account');
      await _signOut();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (currentUserId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.profile)),
        body: EmptyState(
          icon: Icons.person_outline,
          text: l.guestProfile,
          action: FilledButton(
            onPressed: () {
              ref.read(guestProvider.notifier).state = false;
              context.go('/welcome');
            },
            child: Text(l.signIn),
          ),
        ),
      );
    }
    final profile = ref.watch(profileProvider);
    final areas = ref.watch(areasProvider).value ?? [];
    final kids = ref.watch(childrenProvider).value ?? [];
    final lang = ref.watch(localeProvider).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.profile)),
      body: profile.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(profileProvider)),
        data: (p) {
          if (p != null) _fill(p);
          return ListView(padding: const EdgeInsets.all(16), children: [
            Text(l.language, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [ButtonSegment(value: 'ar', label: Text(l.arabic)), ButtonSegment(value: 'en', label: Text(l.english))],
              selected: {lang},
              onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
            ),
            const SizedBox(height: 20),
            TextField(controller: _name, decoration: InputDecoration(labelText: l.fullName)),
            const SizedBox(height: 12),
            TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.phoneOptional)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              initialValue: _area,
              decoration: InputDecoration(labelText: l.homeArea),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.allAreas)),
                for (final a in areas) DropdownMenuItem<int?>(value: a['id'] as int, child: Text(context.pick(a, 'name'))),
              ],
              onChanged: (v) => setState(() => _area = v),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
            SectionHeader(l.myChildren, onMore: null),
            for (final c in kids)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(c.label(context)),
                    subtitle: Text(c.stage == null ? '' : context.pick(c.stage!, 'name')),
                    onTap: () => context.push('/add-child', extra: c),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l.delete,
                      onPressed: () async {
                        final failure = l.genericError;
                        final messenger = ScaffoldMessenger.of(context);
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (d) => AlertDialog(
                            content: Text('${l.delete} ${c.label(context)}?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(d, false), child: Text(l.cancel)),
                              FilledButton(onPressed: () => Navigator.pop(d, true), child: Text(l.delete)),
                            ],
                          ),
                        );
                        if (confirmed != true) return;
                        try {
                          await db.from('children').delete().eq('id', c.id);
                          ref.invalidate(childrenProvider);
                        } catch (_) {
                          messenger.showSnackBar(SnackBar(content: Text(failure)));
                        }
                      },
                    ),
                  ),
                ),
              ),
            OutlinedButton.icon(icon: const Icon(Icons.add), label: Text(l.addChild), onPressed: () => context.push('/add-child')),
            const Divider(height: 32),
            ListTile(leading: const Icon(Icons.notifications_none), title: Text(l.notifications), onTap: () => context.push('/notifications')),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text(l.privacyPolicy),
              onTap: () => showDialog<void>(context: context, builder: (c) => AlertDialog(title: Text(l.privacyPolicy), content: Text(l.privacyBody))),
            ),
            ListTile(leading: const Icon(Icons.file_download_outlined), title: Text(l.exportData), onTap: _export),
            ListTile(leading: const Icon(Icons.logout), title: Text(l.signOut), onTap: _signOut),
            ListTile(
              leading: Icon(Icons.delete_forever, color: Theme.of(context).colorScheme.error),
              title: Text(l.deleteAccount, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              onTap: _deleteAccount,
            ),
          ]);
        },
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final items = ref.watch(notificationsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.notifications)),
      body: items.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(notificationsProvider)),
        data: (rows) {
          if (rows.isEmpty) return EmptyState(icon: Icons.notifications_none, text: l.noNotifications);
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => Card(
              child: ListTile(
                title: Text(context.pick(rows[i], 'title'), style: TextStyle(fontWeight: rows[i]['read_at'] == null ? FontWeight.w700 : FontWeight.w400)),
                subtitle: Text('${context.pick(rows[i], 'body')}\n${context.formatDate(rows[i]['created_at'] as String?)}'),
                isThreeLine: true,
                onTap: () async {
                  await db.from('notifications').update({'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', rows[i]['id'] as String);
                  ref.invalidate(notificationsProvider);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
