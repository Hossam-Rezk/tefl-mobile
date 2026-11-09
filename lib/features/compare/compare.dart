import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';
import '../directory/directory.dart';

final compareProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, joinedIds) {
  return withRetry(() => db
      .from('providers')
      .select('*,areas(name_ar,name_en),school_details(*),nursery_details(*)')
      .inFilter('id', joinedIds.split(',')));
});

class CompareScreen extends ConsumerWidget {
  const CompareScreen({super.key, required this.ids});
  final List<String> ids;

  String _join(BuildContext c, Object? value) {
    final list = (value as List?)?.cast<Object>() ?? const [];
    return list.isEmpty ? c.l.notAvailable : list.join('، ');
  }

  String _ages(BuildContext c, Map? d) {
    if (d == null) return c.l.notAvailable;
    final min = d['min_age_months'] as int?;
    final max = d['max_age_months'] as int?;
    if (min == null && max == null) return c.l.notAvailable;
    return '${min ?? '?'} - ${c.l.months(max ?? min!)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final key = ids.join(',');
    final data = ref.watch(compareProvider(key));
    return Scaffold(
      appBar: AppBar(title: Text(l.compare)),
      body: data.when(
        loading: () => const Loading(),
        error: (_, __) => ErrorRetry(onRetry: () => ref.invalidate(compareProvider(key))),
        data: (rows) {
          final isSchool = rows.first['type'] == 'school';
          Map? school(Map p) => p['school_details'] as Map?;
          Map? nursery(Map p) => p['nursery_details'] as Map?;
          final attributes = <(String, String Function(Map))>[
            (l.location, (p) => context.pick(p['areas'] as Map, 'name')),
            (l.fees, (p) => feesLabel(context, p)),
            if (isSchool) ...[
              (l.curricula, (p) => _join(context, school(p)?['curricula'])),
              (l.languages, (p) => _join(context, school(p)?['languages'])),
              (l.educationalStages, (p) => _join(context, school(p)?['educational_stages'])),
              (l.services, (p) => _join(context, school(p)?['services'])),
              (l.activities, (p) => _join(context, school(p)?['activities'])),
              (l.admission, (p) => (school(p)?['admission_requirements'] as String?) ?? l.notAvailable),
              (l.minAge, (p) {
                final m = school(p)?['min_admission_age_months'] as int?;
                return m == null ? l.notAvailable : l.months(m);
              }),
            ] else ...[
              (l.ageRange, (p) => _ages(context, nursery(p))),
              (l.workingHours, (p) => (nursery(p)?['working_hours'] as String?) ?? l.notAvailable),
              (l.languages, (p) => _join(context, nursery(p)?['languages'])),
              (l.services, (p) => _join(context, nursery(p)?['services'])),
            ],
          ];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                dataRowMaxHeight: double.infinity,
                dataRowMinHeight: 56,
                columnSpacing: 20,
                headingRowHeight: 72,
                columns: [
                  const DataColumn(label: SizedBox(width: 90)),
                  for (final p in rows)
                    DataColumn(label: SizedBox(width: 150, child: Text(context.pick(p, 'name'), maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)))),
                ],
                rows: [
                  for (final (label, read) in attributes)
                    DataRow(cells: [
                      DataCell(SizedBox(width: 90, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)))),
                      for (final p in rows)
                        DataCell(SizedBox(width: 150, child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(read(p))))),
                    ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
