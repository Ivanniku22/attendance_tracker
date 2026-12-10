import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/widgets/confirm_delete.dart';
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

  String get _subjectName {
    for (final subject in widget.subjects) {
      if (subject.id == _subjectId) return subject.name;
    }
    return widget.subjects.first.name;
  }

  String _format(int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }

  /// Slides up a picker from the bottom, with a Done button above it.
  void _showPicker(Widget picker) {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => Container(
        height: 300,
        color: CupertinoColors.systemBackground.resolveFrom(popupContext),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: CupertinoButton(
                  onPressed: () => Navigator.of(popupContext).pop(),
                  child: const Text('Done'),
                ),
              ),
              Expanded(child: picker),
            ],
          ),
        ),
      ),
    );
  }

  void _pickSubject() {
    final index = widget.subjects.indexWhere((s) => s.id == _subjectId);
    _showPicker(
      CupertinoPicker(
        itemExtent: 36,
        scrollController: FixedExtentScrollController(
          initialItem: index < 0 ? 0 : index,
        ),
        onSelectedItemChanged: (i) {
          HapticFeedback.selectionClick();
          setState(() => _subjectId = widget.subjects[i].id);
        },
        children: [
          for (final subject in widget.subjects)
            Center(child: Text(subject.name)),
        ],
      ),
    );
  }

  void _pickTime({required bool isStart}) {
    final current = isStart ? _start : _end;
    _showPicker(
      CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: DateTime(2000, 1, 1, current ~/ 60, current % 60),
        use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        onDateTimeChanged: (value) {
          HapticFeedback.selectionClick();
          setState(() {
            final minutes = value.hour * 60 + value.minute;
            if (isStart) {
              _start = minutes;
            } else {
              _end = minutes;
            }
            _error = null;
          });
        },
      ),
    );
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

  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this class?',
      message: 'It will be removed from your timetable.',
    );
    if (!confirmed || !mounted) return;

    context.read<TimetableBloc>().add(SlotDeleted(widget.slot!.id));
    Navigator.of(context).pop();
  }

  Widget _valueRow(String text, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 17,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 16,
              color: CupertinoColors.tertiaryLabel.resolveFrom(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = CupertinoTheme.of(context).textTheme.navTitleTextStyle;
    final labelStyle = TextStyle(
      color: Color(0xFF0B7A75),
      fontWeight: FontWeight.w500,
    );

    Widget label(String text) => SizedBox(
      width: 100,
      child: Text(text, style: labelStyle),
    );

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  CupertinoButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Class' : 'New Class',
                      textAlign: TextAlign.center,
                      style: titleStyle,
                    ),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _submit();
                    },
                    child: Text(
                      _isEditing ? 'Save' : 'Add',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            CupertinoFormSection.insetGrouped(
              footer: _error == null
                  ? null
                  : Text(
                _error!,
                style: TextStyle(
                  color: const Color(0xFF0B7A75),
                ),
              ),
              children: [
                CupertinoFormRow(
                  prefix: label('Subject'),
                  child: _valueRow(_subjectName, _pickSubject),
                ),
                CupertinoFormRow(
                  prefix: label('Starts'),
                  child: _valueRow(
                    _format(_start),
                        () => _pickTime(isStart: true),
                  ),
                ),
                CupertinoFormRow(
                  prefix: label('Ends'),
                  child: _valueRow(
                    _format(_end),
                        () => _pickTime(isStart: false),
                  ),
                ),
              ],
            ),
            CupertinoFormSection.insetGrouped(
              header: Text('DAY', style: labelStyle.copyWith(fontSize: 13)),
              children: [
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: SizedBox(
                    width: double.infinity,
                    child: CupertinoSlidingSegmentedControl<int>(
                      groupValue: _weekday,
                      children: {
                        for (var i = 0; i < 7; i++)
                          i + 1: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text(
                              _dayNames[i],
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                      },
                      onValueChanged: (value) {
                        HapticFeedback.lightImpact();
                        if (value != null) setState(() => _weekday = value);
                      },
                    ),
                  ),
                ),
              ],
            ),
            if (_isEditing)
              CupertinoButton(
                onPressed: _delete,
                child: const Text(
                  'Delete Class',
                  style: TextStyle(color: CupertinoColors.destructiveRed),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}