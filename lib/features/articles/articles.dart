import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

final articleCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return withRetry(() => db.from('article_categories').select().neq('name_en', 'Daily care').order('id'));
});

final articlesProvider = FutureProvider.family<List<Map<String, dynamic>>, int?>((ref, categoryId) async {
  const select = 'id,title_ar,title_en,article_categories!inner(name_ar,name_en)';
  final query = db.from('articles').select(select).neq('article_categories.name_en', 'Daily care');
  final filtered = categoryId == null ? query : query.eq('category_id', categoryId);
  return withRetry(() => filtered.order('created_at'));
});

final articleProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  final key = 'article_$id';
  try {
    final row = await withRetry(() => db.from('articles').select('*,article_categories(name_ar,name_en)').eq('id', id).single());
    await AppCache.putJson(key, row);
    return row;
  } catch (_) {
    final cached = AppCache.getJson(key);
    if (cached == null) rethrow;
    return Map<String, dynamic>.from(cached as Map);
  }
});

class ArticlesScreen extends ConsumerStatefulWidget {
  const ArticlesScreen({super.key});
  @override
  ConsumerState<ArticlesScreen> createState() => _ArticlesState();
}

class _ArticlesState extends ConsumerState<ArticlesScreen> {
  int? _category;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final categories = ref.watch(articleCategoriesProvider).value ?? [];
    final articles = ref.watch(articlesProvider(_category));
    return Scaffold(
      appBar: AppBar(title: Text(l.articles)),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(l.all), selected: _category == null, onSelected: (_) => setState(() => _category = null))),
            for (final c in categories)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(context.pick(c, 'name')), selected: _category == c['id'], onSelected: (_) => setState(() => _category = c['id'] as int))),
          ]),
        ),
        Expanded(
          child: articles.when(
            loading: () => const Loading(),
            error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(articlesProvider(_category))),
            data: (rows) => rows.isEmpty
                ? EmptyState(icon: Icons.menu_book_outlined, text: l.noResults)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => Card(
                      child: ListTile(
                        minVerticalPadding: 12,
                        title: Text(context.pick(rows[i], 'title'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(context.pick(rows[i]['article_categories'] as Map, 'name')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/article/${rows[i]['id']}'),
                      ),
                    ),
                  ),
          ),
        ),
      ]),
    );
  }
}

class ArticleScreen extends ConsumerWidget {
  const ArticleScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final article = ref.watch(articleProvider(id));
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(actions: [FavButton(column: 'article_id', id: id)]),
      body: article.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(articleProvider(id))),
        data: (a) {
          final reviewer = a['reviewed_by'] as String?;
          final url = a['source_url'] as String?;
          return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: scheme.errorContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [const Icon(Icons.medical_information_outlined, size: 20), const SizedBox(width: 8), Expanded(child: Text(l.disclaimer))]),
            ),
            const SizedBox(height: 16),
            Text(context.pick(a, 'title'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(context.pick(a['article_categories'] as Map, 'name'), style: TextStyle(color: scheme.primary)),
            const SizedBox(height: 16),
            Text(context.pick(a, 'body'), style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.7)),
            const Divider(height: 32),
            Text(reviewer == null ? l.notReviewed : l.reviewedBy(reviewer), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            if (a['source_reference'] != null) Text('${l.source}: ${a['source_reference']}', style: Theme.of(context).textTheme.bodySmall),
            if (url != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(icon: const Icon(Icons.open_in_new, size: 18), label: Text(l.openSource), onPressed: () => openExternal(context, Uri.parse(url))),
              ),
          ]);
        },
      ),
    );
  }
}
