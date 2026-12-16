import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Scaffold, Theme;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/day_utils.dart';
import '../../../attendance/domain/rules/edit_window.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';
import '../bloc/calendar_state.dart';
import '../widgets/day_details.dart';
import '../widgets/month_grid.dart';

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CalendarBloc>()..add(const CalendarStarted()),
      child: const _CalendarView(),
    );
  }
}

class _CalendarView extends StatefulWidget {
  const _CalendarView();

  @override
  State<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<_CalendarView> {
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

  // The month being shown (always the 1st) and the day you tapped.
  // These are screen details, so the page remembers them itself.
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _selected = dateOnly(DateTime.now());

  void _changeMonth(int delta) {
    HapticFeedback.selectionClick();
    final next = DateTime(_month.year, _month.month + delta, 1);
    final today = dateOnly(DateTime.now());
    final isThisMonth = next.year == today.year && next.month == today.month;

    setState(() {
      _month = next;
      _selected = isThisMonth ? today : next;
    });
  }

  Widget _monthHeader(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
      child: Row(
        children: [
          CupertinoButton(
            padding: const EdgeInsets.all(12),
            onPressed: () => _changeMonth(-1),
            child: const Icon(CupertinoIcons.chevron_left, size: 20),
          ),
          Expanded(
            child: Text(
              '${_months[_month.month - 1]} ${_month.year}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: label,
              ),
            ),
          ),
          CupertinoButton(
            padding: const EdgeInsets.all(12),
            onPressed: () => _changeMonth(1),
            child: const Icon(CupertinoIcons.chevron_right, size: 20),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final today = dateOnly(DateTime.now());

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Calendar'),
            backgroundColor: background,
          ),
          SliverToBoxAdapter(child: _monthHeader(context)),
          BlocBuilder<CalendarBloc, CalendarState>(
            builder: (context, state) {
              return switch (state) {
                CalendarLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CupertinoActivityIndicator()),
                ),
                CalendarFailure(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(message)),
                ),
                CalendarLoaded loaded => SliverToBoxAdapter(
                  child: Column(
                    children: [
                      MonthGrid(
                        month: _month,
                        today: today,
                        selected: _selected,
                        statusOf: loaded.statusOn,
                        onSelect: (day) {
                          HapticFeedback.selectionClick();
                          setState(() => _selected = day);
                        },
                      ),
                      const SizedBox(height: 8),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        height: 0.5,
                        color: CupertinoColors.separator.resolveFrom(context),
                      ),
                      DayDetails(
                        date: _selected,
                        entries: loaded.entriesOn(_selected),
                        onEdit: EditWindow.canEdit(_selected, today: today)
                            ? () => context.go(
                          '/today?date=${toDateKey(_selected)}'
                              '&jump=${DateTime.now().microsecondsSinceEpoch}',
                        )
                            : null,
                      ),
                    ],
                  ),
                ),
              };
            },
          ),
        ],
      ),
    );
  }
}