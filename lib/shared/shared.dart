import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:go_router/go_router.dart';

import '../core/core.dart';

// ---------- Models ----------

class Child {
  Child.fromJson(Map<String, dynamic> j)
      : id = j['id'] as String,
        name = j['name'] as String?,
        gender = j['gender'] as String?,
        status = j['status'] as String,
        dueDate = _date(j['due_date']),
        birthDate = _date(j['birth_date']),
        stage = j['stage'] as Map<String, dynamic>?;

  final String id;
  final String? name;
  final String? gender;
  final String status;
  final DateTime? dueDate;
  final DateTime? birthDate;
  final Map<String, dynamic>? stage;

  bool get expected => status == 'expected';
  static DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String);

  String label(BuildContext c) =>
      (name?.trim().isNotEmpty ?? false) ? name! : (expected ? c.l.myPregnancy : c.l.myBaby);
}

// ---------- Shared data ----------

final childrenProvider = FutureProvider<List<Child>>((ref) async {
  ref.watch(authStateProvider);
  final uid = currentUserId;
  if (uid == null) return [];
  const key = 'children';
  try {
    final rows = await withRetry(() => db.from('children').select().order('created_at'));
    final stages = await withRetry(() => db.from('child_current_stage').select());
    final byChild = {for (final s in stages) s['child_id']: s};
    final merged = [
      for (final r in rows) {...r, 'stage': byChild[r['id']]}
    ];
    await AppCache.putJson(key, merged);
    return merged.map(Child.fromJson).toList();
  } catch (_) {
    final cached = AppCache.getJson(key) as List?;
    if (cached == null) rethrow;
    return cached.map((e) => Child.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
});

final selectedChildIdProvider = StateProvider<String?>((_) => null);

final selectedChildProvider = Provider<Child?>((ref) {
  final kids = ref.watch(childrenProvider).value ?? [];
  if (kids.isEmpty) return null;
  final id = ref.watch(selectedChildIdProvider);
  return kids.firstWhere((c) => c.id == id, orElse: () => kids.first);
});

final areasProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return withRetry(() => db.from('areas').select().order('name_en'));
});

final stagesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return withRetry(() => db.from('stages').select().order('sort_order'));
});

typedef FavKey = (String column, String id);

class FavoritesNotifier extends StateNotifier<Set<FavKey>> {
  FavoritesNotifier(this.ref) : super({}) {
    load();
  }
  final Ref ref;

  Future<void> load() async {
    if (currentUserId == null) {
      state = {};
      return;
    }
    try {
      final rows = await db.from('favorites').select('article_id,provider_id,product_id');
      state = {
        for (final r in rows)
          for (final c in const ['article_id', 'provider_id', 'product_id'])
            if (r[c] != null) (c, r[c] as String)
      };
    } catch (_) {
      // Saved state stays empty offline; the Saved tab shows its cached copy.
    }
  }

  Future<void> toggle(String column, String id) async {
    final key = (column, id);
    final saved = state.contains(key);
    state = saved ? ({...state}..remove(key)) : {...state, key};
    try {
      if (saved) {
        await db.from('favorites').delete().eq(column, id);
      } else {
        await db.from('favorites').insert({'user_id': currentUserId, column: id});
      }
      ref.invalidate(favoriteItemsProvider);
    } catch (_) {
      state = saved ? {...state, key} : ({...state}..remove(key));
      rethrow;
    }
  }
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<FavKey>>((ref) {
  ref.watch(authStateProvider);
  return FavoritesNotifier(ref);
});

final favoriteItemsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(authStateProvider);
  if (currentUserId == null) return [];
  const key = 'favorites';
  try {
    final rows = await withRetry(() => db.from('favorites').select(
        'id,created_at,articles(id,title_ar,title_en),providers(id,name_ar,name_en,type,image_path),products(id,name_ar,name_en,image_path)').order('created_at', ascending: false));
    await AppCache.putJson(key, rows);
    return rows;
  } catch (_) {
    final cached = AppCache.getJson(key) as List?;
    if (cached == null) rethrow;
    return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
});

// ---------- Widgets ----------

/// image_path holds a Storage path or, for seeded catalog rows, the source URL.
String? imageUrl(String? path) {
  if (path == null || path.isEmpty) return null;
  if (path.startsWith('http')) return path;
  return db.storage.from('content-images').getPublicUrl(path);
}

class NetImage extends StatelessWidget {
  const NetImage(this.path, {super.key, this.icon = Icons.image_outlined, this.fit = BoxFit.contain, this.color});
  final String? path;
  final IconData icon;
  final BoxFit fit;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl(path);
    final placeholder = Container(
      color: color ?? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: .4),
      alignment: Alignment.center,
      child: Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
    );
    if (url == null) return placeholder;
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      httpHeaders: const {'User-Agent': 'Mozilla/5.0 (Linux; Android 14) TEFL/1.0'},
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) => placeholder,
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.wifi_off_rounded, size: 48),
            const SizedBox(height: 12),
            Text(context.l.genericError, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(context.l.retry)),
          ]),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ]),
        ),
      );
}

class Loading extends StatelessWidget {
  const Loading({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class FavButton extends ConsumerWidget {
  const FavButton({super.key, required this.column, required this.id});
  final String column;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(favoritesProvider).contains((column, id));
    return IconButton(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? Colors.pink : null),
      tooltip: context.l.tabSaved,
      onPressed: () async {
        if (currentUserId == null) {
          context.toast(context.l.signInToSave);
          return;
        }
        final failure = context.l.genericError;
        final messenger = ScaffoldMessenger.of(context);
        try {
          await ref.read(favoritesProvider.notifier).toggle(column, id);
        } catch (_) {
          messenger.showSnackBar(SnackBar(content: Text(failure)));
        }
      },
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onMore});
  final String title;
  final VoidCallback? onMore;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 8, 8),
        child: Row(children: [
          Expanded(
              child: Text(title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          if (onMore != null) TextButton(onPressed: onMore, child: Text(context.l.seeAll)),
        ]),
      );
}

class ProductTile extends StatelessWidget {
  const ProductTile({super.key, required this.product, required this.price, this.currency = 'EGP'});
  final Map product;
  final num? price;
  final String currency;
  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/product/${product['id']}'),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Container(color: Colors.white, width: double.infinity, padding: const EdgeInsets.all(8), child: NetImage(product['image_path'] as String?, icon: Icons.shopping_bag_outlined, color: Colors.white))),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.pick(product, 'name'), maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                if (price != null)
                  Text('${context.l.from} ${context.money(price!, currency)}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)),
              ]),
            ),
          ]),
        ),
      );
}
