import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show TimeOfDay;

import '../../../../core/widgets/subject_color.dart';
import '../../../attendance/domain/entities/attendance_record.dart';
import '../bloc/calendar_state.dart';

/// What was marked on one day. Read-only.
class DayDetails extends StatelessWidget {
  const DayDetails({
    super.key,
    required this.date,
    required this.entries,
    this.onEdit,
  });

  final DateTime date;
  final List<CalendarEntry> entries;

  /// Shown as an "Edit" button when not null (only for days you may change).
  final VoidCallback? onEdit;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _time(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    final dateText =
        '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dateText,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ),
                ),
              ),
              if (onEdit != null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Edit',
                      style: TextStyle(fontSize: 16, color: accent),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Nothing marked on this day',
                  style: TextStyle(color: secondary),
                ),
              ),
            )
          else
            for (final entry in entries)
              _EntryRow(
                entry: entry,
                timeText: entry.slot == null
                    ? 'Not in timetable'
                    : '${_time(context, entry.slot!.startMinutes)} – '
                    '${_time(context, entry.slot!.endMinutes)}',
              ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry, required this.timeText});

  final CalendarEntry entry;
  final String timeText;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            width: 0.5,
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: subjectColor(context, entry.subject.id),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.subject.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeText,
                  style: TextStyle(fontSize: 13, color: secondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusPill(status: entry.record.status),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (status) {
      AttendanceStatus.present => (
      'Present',
      CupertinoColors.systemGreen.resolveFrom(context),
      ),
      AttendanceStatus.absent => (
      'Absent',
      CupertinoColors.systemRed.resolveFrom(context),
      ),
      AttendanceStatus.cancelled => (
      'Cancelled',
      CupertinoColors.systemGrey.resolveFrom(context),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}