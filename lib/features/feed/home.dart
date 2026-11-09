import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

class FeedResult {
  FeedResult(this.data, {required this.offline});
  final Map<String, dynamic> data;
  final bool offline;
}

/// One round trip to get_feed; falls back to the last cached feed when offline.
final feedProvider = FutureProvider.family<FeedResult, String>((ref, childId) async {
  final key = 'feed_$childId';
  try {
    final res = await withRetry(() => db.rpc('get_feed', params: {'p_child_id': childId}));
    final data = Map<String, dynamic>.from(res as Map);
    await AppCache.putJson(key, data);
    return FeedResult(data, offline: false);
  } catch (_) {
    final cached = AppCache.getJson(key);
    if (cached == null) rethrow;
    return FeedResult(Map<String, dynamic>.from(cached as Map), offline: true);
  }
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    if (currentUserId == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.appName)),
        body: EmptyState(
          icon: Icons.child_friendly_rounded,
          text: '${l.guestHome}\n\n${l.guestHomeBody}',
          action: FilledButton(
            onPressed: () {
              ref.read(guestProvider.notifier).state = false;
              context.go('/welcome');
            },
            child: Text(l.signUp),
          ),
        ),
      );
    }
    final children = ref.watch(childrenProvider);
    final selected = ref.watch(selectedChildProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            tooltip: l.notifications,
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: children.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(childrenProvider)),
        data: (kids) {
          if (kids.isEmpty || selected == null) {
            return EmptyState(
              icon: Icons.pregnant_woman,
              text: '${l.addFirst}\n\n${l.addFirstBody}',
              action: FilledButton(onPressed: () => context.push('/add-child'), child: Text(l.addNow)),
            );
          }
          return _Feed(child: selected, kids: kids);
        },
      ),
    );
  }
}

class _Feed extends ConsumerWidget {
  const _Feed({required this.child, required this.kids});
  final Child child;
  final List<Child> kids;

  Future<void> _markBorn(BuildContext context, WidgetRef ref) async {
    final today = DateTime.now();
    final failure = context.l.genericError;
    final messenger = ScaffoldMessenger.of(context);
    final picked = await showDatePicker(
      context: context,
      firstDate: today.subtract(const Duration(days: 120)),
      lastDate: today,
      initialDate: today,
      helpText: context.l.birthDate,
    );
    if (picked == null) return;
    try {
      await db.from('children').update({'status': 'born', 'birth_date': isoDate(picked)}).eq('id', child.id);
      ref.invalidate(childrenProvider);
      ref.invalidate(feedProvider(child.id));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final feed = ref.watch(feedProvider(child.id));
    final overdue = child.expected && child.dueDate != null && shouldAskIfBorn(child.dueDate!, DateTime.now());

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(childrenProvider);
        ref.invalidate(feedProvider(child.id));
        await ref.read(feedProvider(child.id).future);
      },
      child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        SizedBox(
          height: 52,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            for (final k in kids)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(k.label(context)),
                  selected: k.id == child.id,
                  onSelected: (_) => ref.read(selectedChildIdProvider.notifier).state = k.id,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ActionChip(avatar: const Icon(Icons.add, size: 18), label: Text(l.addChild), onPressed: () => context.push('/add-child')),
            ),
          ]),
        ),
        if (overdue)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.arrivedTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l.arrivedBody),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => _markBorn(context, ref), child: Text(l.enterBirthDate)),
                ]),
              ),
            ),
          ),
        feed.when(
          loading: () => const Padding(padding: EdgeInsets.all(48), child: Loading()),
          error: (_, __) => Padding(padding: const EdgeInsets.all(24), child: ErrorRetry(onRetry: () => ref.invalidate(feedProvider(child.id)))),
          data: (r) => _FeedBody(result: r),
        ),
      ]),
    );
  }
}

class _FeedBody extends StatelessWidget {
  const _FeedBody({required this.result});
  final FeedResult result;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = result.data;
    final stage = Map<String, dynamic>.from(d['stage'] as Map);
    final articles = (d['articles'] as List).cast<Map>();
    final tips = (d['tips'] as List).cast<Map>();
    final products = (d['products'] as List).cast<Map>();
    final scheme = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (result.offline)
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [const Icon(Icons.cloud_off, size: 18), const SizedBox(width: 8), Expanded(child: Text(l.offlineNotice))]),
        ),
      Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [scheme.primary, scheme.tertiary]),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          const CircleAvatar(radius: 26, backgroundColor: Colors.white24, child: Icon(Icons.child_care, color: Colors.white, size: 30)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(context.pick(stage, 'name'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      if (tips.isNotEmpty) ...[
        SectionHeader(l.dailyTips),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: tips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => SizedBox(
              width: 260,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Icon(Icons.lightbulb_outline, color: scheme.primary, size: 20),
                      const SizedBox(width: 6),
                      Expanded(child: Text(context.pick(tips[i], 'title'), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 8),
                    Expanded(child: Text(context.pick(tips[i], 'body'), overflow: TextOverflow.fade)),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ],
      if (articles.isNotEmpty) ...[
        SectionHeader(l.thisMonth, onMore: () => context.push('/articles')),
        for (final a in articles.take(5))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Card(
              child: ListTile(
                minVerticalPadding: 12,
                leading: CircleAvatar(backgroundColor: scheme.primaryContainer, child: Icon(Icons.menu_book_outlined, color: scheme.primary)),
                title: Text(context.pick(a, 'title'), style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(context.pick(a, 'category')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/article/${a['id']}'),
              ),
            ),
          ),
      ],
      if (products.isNotEmpty) ...[
        SectionHeader(l.youllNeed, onMore: () => context.go('/products')),
        SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => SizedBox(
              width: 160,
              child: ProductTile(product: products[i], price: products[i]['min_price'] as num?, currency: (products[i]['currency'] ?? 'EGP') as String),
            ),
          ),
        ),
      ],
    ]);
  }
}
