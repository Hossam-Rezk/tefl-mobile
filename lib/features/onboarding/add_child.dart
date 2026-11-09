import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/core.dart';
import '../../shared/shared.dart';

class AddChildScreen extends ConsumerStatefulWidget {
  const AddChildScreen({super.key, this.existing});
  final Child? existing;
  @override
  ConsumerState<AddChildScreen> createState() => _AddChildState();
}

class _AddChildState extends ConsumerState<AddChildScreen> {
  final _form = GlobalKey<FormState>();
  late bool _pregnant;
  bool _useWeek = true;
  final _week = TextEditingController();
  final _name = TextEditingController();
  DateTime? _date;
  String? _gender;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existing;
    _pregnant = c?.expected ?? true;
    _name.text = c?.name ?? '';
    _gender = c?.gender;
    if (c != null) {
      _useWeek = false;
      _date = c.expected ? c.dueDate : c.birthDate;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _date ?? today;
    final first = _pregnant ? today.subtract(const Duration(days: 30)) : DateTime(today.year - 18);
    final last = _pregnant ? today.add(const Duration(days: 300)) : today;
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: initial.isBefore(first) || initial.isAfter(last) ? today : initial,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final now = DateTime.now();
    final usingWeek = _pregnant && _useWeek;
    final date = usingWeek ? dueDateFromWeek(int.parse(_week.text), now) : _date;
    if (date == null) {
      context.toast(context.l.pickDate);
      return;
    }
    final name = _name.text.trim();
    final row = {
      'name': name.isEmpty ? null : name,
      'gender': _gender,
      'status': _pregnant ? 'expected' : 'born',
      'due_date': _pregnant ? isoDate(date) : (widget.existing?.dueDate == null ? null : isoDate(widget.existing!.dueDate!)),
      'birth_date': _pregnant ? null : isoDate(date),
    };
    setState(() => _busy = true);
    try {
      if (_editing) {
        await db.from('children').update(row).eq('id', widget.existing!.id);
      } else {
        final created = await db.from('children').insert({...row, 'mother_id': currentUserId}).select('id').single();
        ref.read(selectedChildIdProvider.notifier).state = created['id'] as String;
      }
      ref.invalidate(childrenProvider);
      if (!mounted) return;
      if (_editing) {
        context.pop();
        return;
      }
      final l = context.l;
      final another = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.addAnother),
          content: Text(l.addAnotherBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.notNow)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.yes)),
          ],
        ),
      );
      if (!mounted) return;
      if (another == true) {
        context.pushReplacement('/add-child');
      } else {
        context.pop();
      }
    } catch (_) {
      if (mounted) context.toast(context.l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? l.editChild : l.addChild)),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          Text(l.isPregnant, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: [ButtonSegment(value: true, label: Text(l.yes)), ButtonSegment(value: false, label: Text(l.no))],
            selected: {_pregnant},
            onSelectionChanged: (s) => setState(() {
              _pregnant = s.first;
              _date = null;
            }),
          ),
          const SizedBox(height: 20),
          if (_pregnant) ...[
            SegmentedButton<bool>(
              segments: [ButtonSegment(value: true, label: Text(l.useWeek)), ButtonSegment(value: false, label: Text(l.useDueDate))],
              selected: {_useWeek},
              onSelectionChanged: (s) => setState(() => _useWeek = s.first),
            ),
            const SizedBox(height: 16),
          ],
          if (_pregnant && _useWeek)
            TextFormField(
              controller: _week,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.weekLabel),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return (n == null || n < 1 || n > 40) ? l.invalidWeek : null;
              },
            )
          else
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_month),
              onPressed: _pickDate,
              label: Text(_date == null ? (_pregnant ? l.useDueDate : l.birthDate) : context.formatDate(_date!.toIso8601String())),
            ),
          const SizedBox(height: 20),
          TextFormField(controller: _name, decoration: InputDecoration(labelText: l.childNameOptional)),
          const SizedBox(height: 20),
          Text(l.gender),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: Text(l.boy), selected: _gender == 'male', onSelected: (s) => setState(() => _gender = s ? 'male' : null)),
            ChoiceChip(label: Text(l.girl), selected: _gender == 'female', onSelected: (s) => setState(() => _gender = s ? 'female' : null)),
          ]),
          const SizedBox(height: 28),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l.save)),
        ]),
      ),
    );
  }
}
