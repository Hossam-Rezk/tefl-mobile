import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

const providerTypes = ['obstetrician', 'pediatrician', 'maternity_hospital', 'childrens_hospital', 'nursery', 'school'];

String typeLabel(BuildContext c, String type) => switch (type) {
      'obstetrician' => c.l.typeObstetrician,
      'pediatrician' => c.l.typePediatrician,
      'maternity_hospital' => c.l.typeMaternity,
      'childrens_hospital' => c.l.typeChildrens,
      'nursery' => c.l.typeNursery,
      _ => c.l.typeSchool,
    };

IconData typeIcon(String type) => switch (type) {
      'obstetrician' => Icons.pregnant_woman,
      'pediatrician' => Icons.child_care,
      'maternity_hospital' || 'childrens_hospital' => Icons.local_hospital,
      'nursery' => Icons.toys,
      _ => Icons.school,
    };

String feesLabel(BuildContext c, Map p) {
  final min = p['fees_min'] as num?;
  final max = p['fees_max'] as num?;
  if (min == null && max == null) return c.l.feesContact;
  final cur = (p['fees_currency'] ?? 'EGP') as String;
  final amount = (min != null && max != null && min != max)
      ? '${c.number(min)} - ${c.money(max, cur)}'
      : c.money(min ?? max!, cur);
  return switch (p['type']) {
    'school' => c.l.feesPerYear(amount),
    'nursery' => c.l.feesPerMonth(amount),
    _ => c.l.feesPerVisit(amount),
  };
}

class DirectoryScreen extends ConsumerStatefulWidget {
  const DirectoryScreen({super.key});
  @override
  ConsumerState<DirectoryScreen> createState() => _DirectoryState();
}

class _DirectoryState extends ConsumerState<DirectoryScreen> {
  static const _pageSize = 20;
  final _search = TextEditingController();
  String? _type;
  int? _area;
  bool _forStage = true;
  bool _loading = true;
  bool _error = false;
  bool _hasMore = false;
  List<Map<String, dynamic>> _items = [];
  final Set<String> _compare = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _loading = !more;
      _error = false;
    });
    try {
      final child = ref.read(selectedChildProvider);
      final res = await withRetry(() => db.rpc('search_directory', params: {
            'p_child_id': _type == null && _forStage ? child?.id : null,
            'p_type': _type,
            'p_area_id': _area,
            'p_query': _search.text,
            'p_limit': _pageSize,
            'p_offset': more ? _items.length : 0,
          }));
      final rows = (res as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (!mounted) return;
      setState(() {
        _items = more ? [..._items, ...rows] : rows;
        _hasMore = rows.length == _pageSize;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = true;
        });
      }
    }
  }

  void _toggleCompare(Map<String, dynamic> p) {
    final id = p['id'] as String;
    setState(() {
      if (_compare.remove(id)) return;
      final selectedTypes = _items.where((e) => _compare.contains(e['id'])).map((e) => e['type']).toSet();
      if (_compare.length >= 3 || (selectedTypes.isNotEmpty && !selectedTypes.contains(p['type']))) {
        context.toast(context.l.compareLimit);
        return;
      }
      _compare.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final areas = ref.watch(areasProvider).value ?? [];
    ref.listen(selectedChildProvider, (prev, next) {
      if (prev?.id != next?.id) _load();
    });
    final hasChild = ref.watch(selectedChildProvider) != null;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.tabDirectory),
          bottom: TabBar(tabs: [Tab(text: l.list), Tab(text: l.map)]),
        ),
        floatingActionButton: _compare.length >= 2
            ? FloatingActionButton.extended(
                icon: const Icon(Icons.compare_arrows),
                label: Text(l.compareCount(_compare.length)),
                onPressed: () => context.push('/compare', extra: _compare.toList()),
              )
            : null,
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _load(),
              decoration: InputDecoration(hintText: l.searchDirectory, prefixIcon: const Icon(Icons.search), isDense: true),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
              if (hasChild)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(label: Text(l.forMyStage), selected: _forStage && _type == null, onSelected: (s) {
                    setState(() {
                      _forStage = s;
                      if (s) _type = null;
                    });
                    _load();
                  }),
                ),
              for (final t in providerTypes)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(label: Text(typeLabel(context, t)), selected: _type == t, onSelected: (s) {
                    setState(() {
                      _type = s ? t : null;
                      _compare.clear();
                    });
                    _load();
                  }),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: DropdownButtonFormField<int?>(
              initialValue: _area,
              isDense: true,
              decoration: InputDecoration(labelText: l.area, isDense: true),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.allAreas)),
                for (final a in areas) DropdownMenuItem<int?>(value: a['id'] as int, child: Text(context.pick(a, 'name'))),
              ],
              onChanged: (v) {
                setState(() => _area = v);
                _load();
              },
            ),
          ),
          Expanded(
            child: _loading
                ? const Loading()
                : _error
                    ? ErrorRetry(onRetry: _load)
                    : TabBarView(physics: const NeverScrollableScrollPhysics(), children: [_buildList(context), _buildMap(context)]),
          ),
        ]),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final l = context.l;
    if (_items.isEmpty) return EmptyState(icon: Icons.search_off, text: l.noResults);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: _items.length + (_hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        if (i == _items.length) return OutlinedButton(onPressed: () => _load(more: true), child: Text(l.loadMore));
        final p = _items[i];
        final comparable = p['type'] == 'nursery' || p['type'] == 'school';
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/provider/${p['id']}'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: SizedBox(width: 60, height: 60, child: NetImage(p['image_path'] as String?, icon: typeIcon(p['type'] as String), fit: BoxFit.cover))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.pick(p, 'name'), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text('${typeLabel(context, p['type'] as String)} · ${context.pick(p, 'area')}', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Text(feesLabel(context, p), style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 13)),
                  ]),
                ),
                if (comparable)
                  Checkbox(value: _compare.contains(p['id']), onChanged: (_) => _toggleCompare(p))
                else
                  const Icon(Icons.chevron_right),
              ]),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMap(BuildContext context) {
    final located = _items.where((p) => p['latitude'] != null && p['longitude'] != null).toList();
    return FlutterMap(
      options: const MapOptions(initialCenter: LatLng(30.04, 31.33), initialZoom: 10.5),
      children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.tefl.tefl'),
        MarkerLayer(markers: [
          for (var i = 0; i < located.length; i++)
            Marker(
              point: _displayPoint(located[i], i),
              width: 44,
              height: 44,
              child: GestureDetector(
                onTap: () => context.push('/provider/${located[i]['id']}'),
                child: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Icon(typeIcon(located[i]['type'] as String), color: Colors.white, size: 20),
                ),
              ),
            ),
        ]),
        const RichAttributionWidget(attributions: [TextSourceAttribution('OpenStreetMap contributors')]),
      ],
    );
  }

  /// Approximate rows share an area center; fan them out so each stays tappable.
  LatLng _displayPoint(Map p, int index) {
    final lat = (p['latitude'] as num).toDouble();
    final lng = (p['longitude'] as num).toDouble();
    if (p['location_approximate'] != true) return LatLng(lat, lng);
    final angle = index * 2.399963;
    final radius = 0.0022 * math.sqrt(index + 1);
    return LatLng(lat + radius * math.sin(angle), lng + radius * math.cos(angle));
  }
}

final providerDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) {
  return withRetry(() => db.from('providers').select('*,areas(name_ar,name_en)').eq('id', id).single());
});

class ProviderScreen extends ConsumerWidget {
  const ProviderScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final provider = ref.watch(providerDetailProvider(id));
    return Scaffold(
      appBar: AppBar(actions: [FavButton(column: 'provider_id', id: id)]),
      body: provider.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(providerDetailProvider(id))),
        data: (p) {
          final phone = p['phone'] as String?;
          final web = p['website'] as String?;
          final address = p['address'] as String?;
          final lat = p['latitude'] as num?;
          final lng = p['longitude'] as num?;
          final approx = p['location_approximate'] == true;
          final query = (approx || lat == null) ? (address ?? context.pick(p, 'name')) : '$lat,$lng';
          final description = context.pick(p, 'description');
          return ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 32), children: [
            Center(child: ClipOval(child: SizedBox(width: 110, height: 110, child: NetImage(p['image_path'] as String?, icon: typeIcon(p['type'] as String), fit: BoxFit.cover)))),
            const SizedBox(height: 14),
            Text(context.pick(p, 'name'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(typeLabel(context, p['type'] as String), textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            const SizedBox(height: 18),
            if (p['specialty'] != null) _Info(icon: Icons.workspace_premium_outlined, text: p['specialty'] as String),
            _Info(icon: Icons.payments_outlined, text: feesLabel(context, p)),
            _Info(icon: Icons.place_outlined, text: '${context.pick(p['areas'] as Map, 'name')}${address == null ? '' : '\n$address'}'),
            if (approx) _Info(icon: Icons.info_outline, text: l.approxLocation),
            if (description.isNotEmpty) _Info(icon: Icons.notes, text: description),
            _Info(icon: Icons.update, text: l.lastUpdated(context.formatDate(p['updated_at'] as String?))),
            const SizedBox(height: 16),
            if (phone != null) ...[
              FilledButton.icon(icon: const Icon(Icons.call), label: Text('${l.call} $phone'), onPressed: () => openExternal(context, Uri(scheme: 'tel', path: phone))),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              icon: const Icon(Icons.directions),
              label: Text(l.directions),
              onPressed: () => openExternal(context, Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query})),
            ),
            if (web != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(icon: const Icon(Icons.open_in_new), label: Text(l.website), onPressed: () => openExternal(context, Uri.parse(web))),
            ],
          ]);
        },
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.outline),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      );
}
