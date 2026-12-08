import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../subjects/domain/entities/subject.dart';
import '../../domain/entities/timetable_slot.dart';
import '../../domain/validators/slot_validator.dart';
import '../bloc/timetable_bloc.dart';
import '../bloc/timetable_event.dart';

class SlotFormSheet extends StatefulWidget {
  const SlotFormSheet({
    super.key,
    required this.subjects,
    required this.initialWeekday,
    this.slot,
  });

  /// The subjects to choose from.
  final List<Subject> subjects;

  /// The day pre-selected when adding a new class.
  final int initialWeekday;

  /// If null, the form adds a class. Otherwise it edits this one.
  final TimetableSlot? slot;

  @override
  State<SlotFormSheet> createState() => _SlotFormSheetState();
}

class _SlotFormSheetState extends State<SlotFormSheet> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  late String _subjectId;
  late int _weekday;
  late int _start;
  late int _end;
  String? _error;

  bool get _isEditing => widget.slot != null;

  @override
  void initState() {
    super.initState();
    final slot = widget.slot;
    _subjectId = slot?.subjectId ?? widget.subjects.first.id;
    _weekday = slot?.weekday ?? widget.initialWeekday;
    _start = slot?.startMinutes ?? 540; // 9:00 AM
    _end = slot?.endMinutes ?? 600; // 10:00 AM
  }

  String _format(int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;

    setState(() {
      final minutes = picked.hour * 60 + picked.minute;
      if (isStart) {
        _start = minutes;
      } else {
        _end = minutes;
      }
      _error = null;
    });
  }

  void _submit() {
    try {
      SlotValidator.validate(
        weekday: _weekday,
        startMinutes: _start,
        endMinutes: _end,
      );
    } on ValidationException catch (e) {
      setState(() => _error = e.message);
      return;
    }

    final bloc = context.read<TimetableBloc>();
    if (_isEditing) {
      bloc.add(
        SlotUpdated(
          widget.slot!.copyWith(
            subjectId: _subjectId,
            weekday: _weekday,
            startMinutes: _start,
            endMinutes: _end,
          ),
        ),
      );
    } else {
      bloc.add(
        SlotAdded(
          subjectId: _subjectId,
          weekday: _weekday,
          startMinutes: _start,
          endMinutes: _end,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isEditing ? 'Edit class' : 'New class',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          DropdownMenu<String>(
            initialSelection: _subjectId,
            label: const Text('Subject'),
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: [
              for (final subject in widget.subjects)
                DropdownMenuEntry(value: subject.id, label: subject.name),
            ],
            onSelected: (value) {
              if (value != null) setState(() => _subjectId = value);
            },
          ),
          const SizedBox(height: 16),
          const Text('Day'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < 7; i++)
                ChoiceChip(
                  label: Text(_dayNames[i]),
                  selected: _weekday == i + 1,
                  onSelected: (_) => setState(() => _weekday = i + 1),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickTime(isStart: true),
                  child: Text('Starts  ${_format(_start)}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickTime(isStart: false),
                  child: Text('Ends  ${_format(_end)}'),
                ),
              ),
            ],
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: Text(_isEditing ? 'Save changes' : 'Add class'),
            ),
          ),
        ],
      ),
    );
  }
}