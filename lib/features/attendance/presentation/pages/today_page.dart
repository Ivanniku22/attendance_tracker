import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Scaffold, ScaffoldMessenger, SnackBar, Theme, TimeOfDay;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

class _TodayView extends StatelessWidget {
  const _TodayView();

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

  String _formatTime(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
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
      bloc.add(MarkCleared(record.id));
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
      DateTime today,
      ) {
    final classes = loaded.classesOn(today);

    if (classes.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            loaded.slots.isEmpty
                ? 'Your timetable is empty\nAdd classes in the TimeTable tab'
                : 'No classes today',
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
                  _onStatusTap(context, item, status, today),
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
    final dateText =
        '${_weekdays[today.weekday - 1]}, ${today.day} ${_months[today.month - 1]}';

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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  dateText,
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
                  TodayLoaded loaded => _buildClasses(context, loaded, today),
                };
              },
            ),
          ],
        ),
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
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 56,
                  decoration: BoxDecoration(
                    color: subjectColor(context, item.subject.id),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.subject.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: label,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        timeText,
                        style: TextStyle(fontSize: 14, color: secondary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.text,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: summary.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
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
          ],
        ),
      ),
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Text(
              stats.hasData ? '${_formatPercent(stats.percentage)}%' : '–',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: label,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Overall attendance',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: label,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stats.hasData
                        ? '${stats.attended} of ${stats.held} classes attended'
                        : 'Mark a class to get started',
                    style: TextStyle(fontSize: 14, color: secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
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