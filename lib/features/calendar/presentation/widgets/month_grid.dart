import 'package:flutter/cupertino.dart';

import '../../../attendance/domain/entities/day_status.dart';

/// A month of dates in a grid (weeks start on Monday), with a small colored
/// dot under each day that has marks.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.selected,
    required this.statusOf,
    required this.onSelect,
  });

  /// Any date inside the month to show.
  final DateTime month;
  final DateTime today;
  final DateTime selected;

  /// Asks "how did this day go?" for the dot color.
  final DayStatus Function(DateTime day) statusOf;

  final void Function(DateTime day) onSelect;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Color? _dotColor(BuildContext context, DayStatus status) {
    return switch (status) {
      DayStatus.none => null,
      DayStatus.allPresent => CupertinoColors.systemGreen.resolveFrom(context),
      DayStatus.mixed => CupertinoColors.systemOrange.resolveFrom(context),
      DayStatus.allAbsent => CupertinoColors.systemRed.resolveFrom(context),
      DayStatus.onlyCancelled => CupertinoColors.systemGrey.resolveFrom(context),
    };
  }

  Widget _cell(BuildContext context, DateTime date) {
    final accent = CupertinoTheme.of(context).primaryColor;
    final label = CupertinoColors.label.resolveFrom(context);
    final isSelected = date == selected;
    final isToday = date == today;
    final dot = _dotColor(context, statusOf(date));

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onSelect(date),
      child: SizedBox(
        height: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? accent : null,
                shape: BoxShape.circle,
              ),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isToday || isSelected
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: isSelected
                      ? CupertinoColors.white
                      : (isToday ? accent : label),
                ),
              ),
            ),
            const SizedBox(height: 3),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    final first = DateTime(month.year, month.month, 1);
    final leading = first.weekday - 1; // blank cells before the 1st
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final rows = ((leading + daysInMonth) / 7).ceil();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              for (final name in _names)
                Expanded(
                  child: Center(
                    child: Text(
                      name,
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < rows; row++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildSlot(
                      context,
                      row * 7 + col - leading + 1,
                      daysInMonth,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSlot(BuildContext context, int dayNumber, int daysInMonth) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 52);
    }
    return _cell(context, DateTime(month.year, month.month, dayNumber));
  }
}