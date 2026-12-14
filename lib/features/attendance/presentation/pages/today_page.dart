import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Scaffold, ScaffoldMessenger, SnackBar, Theme, TimeOfDay;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/rules/edit_window.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/utils/day_utils.dart';
import '../../../../core/widgets/subject_color.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/attendance_stats.dart';
import '../bloc/today_bloc.dart';
import '../bloc/today_event.dart';
import '../bloc/today_state.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TodayBloc>()..add(const TodayStarted()),
      child: const _TodayView(),
    );
  }
}

class _TodayView extends StatefulWidget {
  const _TodayView();

  @override
  State<_TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<_TodayView> {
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

  DateTime _selectedDay = dateOnly(DateTime.now());

  String _formatTime(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }

  String _dateText(DateTime day, DateTime today) {
    final base =
        '${_weekdays[day.weekday - 1]}, ${day.day} ${_months[day.month - 1]}';
    if (day == today) return '$base · Today';
    if (day == DateTime(today.year, today.month, today.day + 1)) {
      return '$base · Tomorrow';
    }
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return '$base · Yesterday';
    }
    return base;
  }

  void _onStatusTap(
      BuildContext context,
      TodayClass item,
      AttendanceStatus status,
      DateTime day,
      ) {
    final bloc = context.read<TodayBloc>();
    final record = item.record;

    HapticFeedback.lightImpact();

    if (record != null && record.status == status) {
      // Tapped the selected status again: undo it.
      bloc.add(MarkCleared(record));
    } else {
      bloc.add(
        ClassMarked(
          subjectId: item.subject.id,
          slotId: item.slot.id,
          date: day,
          status: status,
        ),
      );
    }
  }

  Widget _buildClasses(
      BuildContext context,
      TodayLoaded loaded,
      DateTime day,
      DateTime today,
      ) {
    final classes = loaded.classesOn(day);

    if (classes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            loaded.slots.isEmpty
                ? 'Your timetable is empty\nAdd classes in the TimeTable tab'
                : (day == today ? 'No classes today' : 'No classes on this day'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final item = classes[index];
            return _ClassCard(
              item: item,
              stats: loaded.statsFor(item.subject),
              timeText:
              '${_formatTime(context, item.slot.startMinutes)} – '
                  '${_formatTime(context, item.slot.endMinutes)}',
              onStatusTap: (status) =>
                  _onStatusTap(context, item, status, day),
            );
          },
          childCount: classes.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final today = dateOnly(DateTime.now());

    // If the app stayed open into a new week, snap back to today.
    final selected =
    EditWindow.canEdit(_selectedDay, today: today) ? _selectedDay : today;

    final weekStart = EditWindow.startOfWeek(today);
    final days = [
      for (var i = 0; i < 7; i++)
        DateTime(weekStart.year, weekStart.month, weekStart.day + i),
    ];

    return BlocListener<TodayBloc, TodayState>(
      listenWhen: (previous, current) =>
      current is TodayLoaded && current.feedback != null,
      listener: (context, state) {
        final feedback = (state as TodayLoaded).feedback!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(feedback.message)));
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Today'),
              backgroundColor: background,
            ),
            SliverToBoxAdapter(
              child: _WeekStrip(
                days: days,
                selected: selected,
                today: today,
                onSelect: (day) {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedDay = day);
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  _dateText(selected, today),
                  style: TextStyle(
                    fontSize: 15,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ),
            BlocBuilder<TodayBloc, TodayState>(
              builder: (context, state) {
                if (state is! TodayLoaded) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }
                return SliverToBoxAdapter(
                  child: _OverallCard(stats: state.overallStats),
                );
              },
            ),
            BlocBuilder<TodayBloc, TodayState>(
              builder: (context, state) {
                return switch (state) {
                  TodayLoading() => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                  TodayFailure(:final message) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(message)),
                  ),
                  TodayLoaded loaded =>
                      _buildClasses(context, loaded, selected, today),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final List<DateTime> days;
  final DateTime selected;
  final DateTime today;
  final void Function(DateTime day) onSelect;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Row(
        children: [
          for (final day in days)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(day),
                child: Column(
                  children: [
                    Text(
                      _names[day.weekday - 1],
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: day == selected ? accent : null,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: day == selected
                              ? CupertinoColors.white
                              : (day == today ? accent : label),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.item,
    required this.stats,
    required this.timeText,
    required this.onStatusTap,
  });

  final TodayClass item;
  final AttendanceStats stats;
  final String timeText;
  final void Function(AttendanceStatus status) onStatusTap;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final selected = item.record?.status;
    final summary = _summary(context, stats);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: subjectColor(context, item.subject.id),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.subject.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                timeText,
                style: TextStyle(fontSize: 13, color: secondary),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 4),
            child: Text(
              summary.text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: summary.color,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 8),
            child: Wrap(
              spacing: 14,
              runSpacing: 2,
              children: [
                _MiniStat(
                  value: stats.attended,
                  label: 'Attended',
                  color: CupertinoColors.systemGreen.resolveFrom(context),
                ),
                _MiniStat(
                  value: stats.missed,
                  label: 'Missed',
                  color: CupertinoColors.systemRed.resolveFrom(context),
                ),
                _MiniStat(
                  value: stats.cancelled,
                  label: 'Cancelled',
                  color: secondary,
                ),
                _MiniStat(
                  value: stats.held,
                  label: 'Total',
                  color: label,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _StatusButton(
                label: 'Present',
                color: CupertinoColors.systemGreen.resolveFrom(context),
                selected: selected == AttendanceStatus.present,
                onTap: () => onStatusTap(AttendanceStatus.present),
              ),
              const SizedBox(width: 8),
              _StatusButton(
                label: 'Absent',
                color: CupertinoColors.systemRed.resolveFrom(context),
                selected: selected == AttendanceStatus.absent,
                onTap: () => onStatusTap(AttendanceStatus.absent),
              ),
              const SizedBox(width: 8),
              _StatusButton(
                label: 'Cancelled',
                color: CupertinoColors.systemGrey.resolveFrom(context),
                selected: selected == AttendanceStatus.cancelled,
                onTap: () => onStatusTap(AttendanceStatus.cancelled),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 0.5,
            color: CupertinoColors.separator.resolveFrom(context),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$value ',
            style: TextStyle(fontWeight: FontWeight.w700, color: color),
          ),
          TextSpan(
            text: label,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ],
      ),
      style: const TextStyle(fontSize: 12),
    );
  }
}

class _OverallCard extends StatelessWidget {
  const _OverallCard({required this.stats});

  final AttendanceStats stats;

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final accent = CupertinoTheme.of(context).primaryColor;
    final fraction = (stats.percentage / 100).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Overall attendance',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: label,
                  ),
                ),
              ),
              Text(
                stats.hasData ? '${_formatPercent(stats.percentage)}%' : '–',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              alignment: Alignment.centerLeft,
              color: accent.withAlpha(40),
              child: FractionallySizedBox(
                widthFactor: fraction,
                child: Container(color: accent),
              ),
            ),
          ),
          if (!stats.hasData) ...[
            const SizedBox(height: 10),
            Text(
              'Mark a class to get started',
              style: TextStyle(fontSize: 14, color: secondary),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _StatColumn(
                value: stats.attended,
                label: 'Attended',
                color: CupertinoColors.systemGreen.resolveFrom(context),
              ),
              _StatColumn(
                value: stats.missed,
                label: 'Missed',
                color: CupertinoColors.systemRed.resolveFrom(context),
              ),
              _StatColumn(
                value: stats.cancelled,
                label: 'Cancelled',
                color: secondary,
              ),
              _StatColumn(
                value: stats.held,
                label: 'Total',
                color: label,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 0.5,
            color: CupertinoColors.separator.resolveFrom(context),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.value,
    required this.label,
    required this.color,
  });

  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// 90.0 shows as "90", 74.6 shows as "74.6".
String _formatPercent(double value) {
  return value == value.roundToDouble()
      ? value.round().toString()
      : value.toStringAsFixed(1);
}

String _classes(int count) => count == 1 ? '1 class' : '$count classes';

/// The one-line summary under a class, with its traffic-light color.
({String text, Color color}) _summary(
    BuildContext context,
    AttendanceStats stats,
    ) {
  final percent = _formatPercent(stats.percentage);

  switch (stats.health) {
    case AttendanceHealth.noData:
      return (
      text: 'No classes marked yet',
      color: CupertinoColors.secondaryLabel.resolveFrom(context),
      );
    case AttendanceHealth.danger:
      return (
      text:
      '$percent% · Attend the next ${_classes(stats.classesToAttend)} to recover',
      color: CupertinoColors.systemRed.resolveFrom(context),
      );
    case AttendanceHealth.warning:
      final skip = stats.classesCanSkip;
      return (
      text: skip == 0
          ? "$percent% · Don't miss the next class"
          : '$percent% · You can skip 1 more class',
      color: CupertinoColors.systemOrange.resolveFrom(context),
      );
    case AttendanceHealth.safe:
      return (
      text: '$percent% · You can skip ${_classes(stats.classesCanSkip)}',
      color: CupertinoColors.systemGreen.resolveFrom(context),
      );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color : color.withAlpha(30),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: selected ? CupertinoColors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}