import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

const _select = '*,product_categories(id,name_ar,name_en),product_stages(stage_id),'
    'product_offers(id,price,currency,product_url,in_stock,updated_at,stores(name))';

final productCategoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) {
  return withRetry(() => db.from('product_categories').select().order('id'));
});

final productsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  const key = 'products';
  try {
    final rows = await withRetry(() => db.from('products').select(_select).order('name_en'));
    await AppCache.putJson(key, rows);
    return rows;
  } catch (_) {
    final cached = AppCache.getJson(key) as List?;
    if (cached == null) rethrow;
    return cached.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
});

num? lowestPrice(Map p) {
  final offers = (p['product_offers'] as List).cast<Map>();
  final inStock = offers.where((o) => o['in_stock'] == true);
  final pool = inStock.isNotEmpty ? inStock : offers;
  if (pool.isEmpty) return null;
  return pool.map((o) => o['price'] as num).reduce((a, b) => a < b ? a : b);
}

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});
  @override
  ConsumerState<ProductsScreen> createState() => _ProductsState();
}

class _ProductsState extends ConsumerState<ProductsScreen> {
  int? _category;
  bool _forStage = true;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final categories = ref.watch(productCategoriesProvider).value ?? [];
    final products = ref.watch(productsProvider);
    final stageId = ref.watch(selectedChildProvider)?.stage?['stage_id'] as int?;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProducts)),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            if (stageId != null)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: FilterChip(label: Text(l.forMyStage), selected: _forStage, onSelected: (s) => setState(() => _forStage = s))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(l.all), selected: _category == null, onSelected: (_) => setState(() => _category = null))),
            for (final c in categories)
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: Text(context.pick(c, 'name')), selected: _category == c['id'], onSelected: (_) => setState(() => _category = c['id'] as int))),
          ]),
        ),
        Expanded(
          child: products.when(
            loading: () => const Loading(),
            error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(productsProvider)),
            data: (rows) {
              final visible = rows.where((p) {
                if (_category != null && p['category_id'] != _category) return false;
                if (_forStage && stageId != null) {
                  return (p['product_stages'] as List).any((s) => s['stage_id'] == stageId);
                }
                return true;
              }).toList();
              if (visible.isEmpty) return EmptyState(icon: Icons.shopping_bag_outlined, text: l.noResults);
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisExtent: 240, crossAxisSpacing: 10, mainAxisSpacing: 10),
                itemCount: visible.length,
                itemBuilder: (_, i) => ProductTile(product: visible[i], price: lowestPrice(visible[i])),
              );
            },
          ),
        ),
      ]),
    );
  }
}

final productProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) {
  return withRetry(() => db.from('products').select(_select).eq('id', id).single());
});

class ProductScreen extends ConsumerWidget {
  const ProductScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final product = ref.watch(productProvider(id));
    return Scaffold(
      appBar: AppBar(actions: [FavButton(column: 'product_id', id: id)]),
      body: product.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(productProvider(id))),
        data: (p) {
          final offers = (p['product_offers'] as List).cast<Map>().toList()
            ..sort((a, b) {
              final stock = (b['in_stock'] == true ? 1 : 0) - (a['in_stock'] == true ? 1 : 0);
              return stock != 0 ? stock : (a['price'] as num).compareTo(b['price'] as num);
            });
          return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
            Container(
              height: 240,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: NetImage(p['image_path'] as String?, icon: Icons.shopping_bag_outlined, color: Colors.white),
            ),
            const SizedBox(height: 16),
            if (p['brand'] != null) Text(p['brand'] as String, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            Text(context.pick(p, 'name'), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(context.pick(p, 'purpose'), style: Theme.of(context).textTheme.bodyLarge),
            SectionHeaderPadding(title: l.whereToBuy),
            for (final (index, o) in offers.indexed) ...[
              _OfferCard(offer: o, best: index == 0 && o['in_stock'] == true),
              const SizedBox(height: 8),
            ],
          ]);
        },
      ),
    );
  }
}

class SectionHeaderPadding extends StatelessWidget {
  const SectionHeaderPadding({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      );
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.best});
  final Map offer;
  final bool best;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final inStock = offer['in_stock'] == true;
    final updated = offer['updated_at'] as String?;
    final stale = updated != null && DateTime.now().difference(DateTime.parse(updated)).inDays > 90;
    final url = offer['product_url'] as String?;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text((offer['stores'] as Map)['name'] as String, style: const TextStyle(fontWeight: FontWeight.w700))),
            if (best) Chip(label: Text(l.bestPrice), visualDensity: VisualDensity.compact),
          ]),
          Text(context.money(offer['price'] as num, (offer['currency'] ?? 'EGP') as String),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('${inStock ? l.inStock : l.outOfStock} · ${l.lastUpdated(context.formatDate(updated))}', style: Theme.of(context).textTheme.bodySmall),
          if (stale) Text(l.priceOld, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
          const SizedBox(height: 10),
          if (url != null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(icon: const Icon(Icons.open_in_new, size: 18), label: Text(l.buy), onPressed: () => openExternal(context, Uri.parse(url))),
            ),
        ]),
      ),
    );
  }
}
