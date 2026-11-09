import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';
import '../directory/directory.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    if (currentUserId == null) {
      return Scaffold(appBar: AppBar(title: Text(l.tabSaved)), body: EmptyState(icon: Icons.favorite_border, text: l.signInToSave));
    }
    final items = ref.watch(favoriteItemsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabSaved)),
      body: items.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(favoriteItemsProvider)),
        data: (rows) {
          if (rows.isEmpty) return EmptyState(icon: Icons.favorite_border, text: l.nothingSaved);
          return RefreshIndicator(
            onRefresh: () => ref.refresh(favoriteItemsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rows.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final r = rows[i];
                final article = r['articles'] as Map?;
                final provider = r['providers'] as Map?;
                final product = r['products'] as Map?;
                final row = article ?? provider ?? product;
                if (row == null) return const SizedBox.shrink();
                final (route, column, icon, base) = article != null
                    ? ('/article/', 'article_id', Icons.menu_book_outlined, 'title')
                    : provider != null
                        ? ('/provider/', 'provider_id', typeIcon(provider['type'] as String), 'name')
                        : ('/product/', 'product_id', Icons.shopping_bag_outlined, 'name');
                return Card(
                  child: ListTile(
                    minVerticalPadding: 12,
                    leading: ClipRRect(borderRadius: BorderRadius.circular(10), child: SizedBox(width: 48, height: 48, child: NetImage(row['image_path'] as String?, icon: icon))),
                    title: Text(context.pick(row, base), maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: FavButton(column: column, id: row['id'] as String),
                    onTap: () => context.push('$route${row['id']}'),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
