import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show FloatingActionButton, Icons, Scaffold, ScaffoldMessenger, SnackBar, Theme, TimeOfDay, showModalBottomSheet, Colors;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/utils/day_utils.dart';
import '../../../../core/widgets/confirm_delete.dart';
import '../../../../core/widgets/day_strip.dart';
import '../../../../core/widgets/subject_color.dart';
import '../../domain/entities/timetable_slot.dart';
import '../bloc/timetable_bloc.dart';
import '../bloc/timetable_event.dart';
import '../bloc/timetable_state.dart';
import '../widgets/slot_form_sheet.dart';

class TimetablePage extends StatelessWidget {
  const TimetablePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TimetableBloc>()..add(const TimetableStarted()),
      child: const _TimetableView(),
    );
  }
}

class _TimetableView extends StatefulWidget {
  const _TimetableView();

  @override
  State<_TimetableView> createState() => _TimetableViewState();
}

class _TimetableViewState extends State<_TimetableView> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  int _selectedDay = DateTime.now().weekday;

  String _formatTime(int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);
  }

  String _countText(int count) {
    if (count == 0) return '';
    return count == 1 ? '1 class' : '$count classes';
  }

  void _openForm(
      BuildContext context,
      TimetableLoaded loaded, {
        TimetableSlot? slot,
      }) {
    if (loaded.subjects.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Add a subject first')));
      return;
    }

    final bloc = context.read<TimetableBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor:
      CupertinoColors.systemGroupedBackground.resolveFrom(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: SlotFormSheet(
          subjects: loaded.subjects,
          initialWeekday: _selectedDay,
          slot: slot,
          dayCounts: [
            for (var day = 1; day <= 7; day++) loaded.slotsOn(day).length,
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndDelete(
      BuildContext context,
      TimetableLoaded loaded,
      TimetableSlot slot,
      ) async {
    final name = loaded.subjectNameOf(slot.subjectId);
    final day = _dayNames[slot.weekday - 1];
    final times =
        '${_formatTime(slot.startMinutes)} – ${_formatTime(slot.endMinutes)}';

    final confirmed = await confirmDelete(
      context,
      title: 'Delete this class?',
      message: '$name ($day, $times) will be removed from your timetable.',
    );
    if (!confirmed || !context.mounted) return;

    context.read<TimetableBloc>().add(SlotDeleted(slot.id));
  }

  Widget _buildDay(BuildContext context, TimetableLoaded loaded) {
    final daySlots = loaded.slotsOn(_selectedDay);

    if (daySlots.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            'No classes on ${_dayNames[_selectedDay - 1]}\nTap + to add one',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 96),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final slot = daySlots[index];
            return _SlotCard(
              name: loaded.subjectNameOf(slot.subjectId),
              color: subjectColor(context, slot.subjectId),
              start: _formatTime(slot.startMinutes),
              end: _formatTime(slot.endMinutes),
              onTap: () => _openForm(context, loaded, slot: slot),
              onDelete: () => _confirmAndDelete(context, loaded, slot),
            );
          },
          childCount: daySlots.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return BlocListener<TimetableBloc, TimetableState>(
      listenWhen: (previous, current) =>
      current is TimetableLoaded && current.feedback != null,
      listener: (context, state) {
        final feedback = (state as TimetableLoaded).feedback!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(feedback.message)));
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('TimeTable'),
              backgroundColor: background,
            ),
            SliverToBoxAdapter(
              child: BlocBuilder<TimetableBloc, TimetableState>(
                builder: (context, state) {
                  final loaded = state is TimetableLoaded ? state : null;
                  final today = DateTime.now();
                  final week = weekDaysOf(today);

                  return DayStrip(
                    values: [for (final day in week) '${day.day}'],
                    captions: [
                      for (var weekday = 1; weekday <= 7; weekday++)
                        loaded == null
                            ? ''
                            : _countText(loaded.slotsOn(weekday).length),
                    ],
                    selectedIndex: _selectedDay - 1,
                    highlightIndex: today.weekday - 1,
                    onSelect: (index) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedDay = index + 1);
                    },
                  );
                },
              ),
            ),
            BlocBuilder<TimetableBloc, TimetableState>(
              builder: (context, state) {
                return switch (state) {
                  TimetableLoading() => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                  TimetableFailure(:final message) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(message)),
                  ),
                  TimetableLoaded loaded => _buildDay(context, loaded),
                };
              },
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Color(0xFF0B7A75),
          heroTag: null,
          onPressed: () {
            HapticFeedback.lightImpact();
            final state = context.read<TimetableBloc>().state;
            if (state is TimetableLoaded) _openForm(context, state);
          },
          child: Icon(Icons.add, color: Colors.white,),
        ),
      ),
    );
  }
}

class _SlotCard extends StatefulWidget {
  const _SlotCard({
    required this.name,
    required this.color,
    required this.start,
    required this.end,
    required this.onTap,
    required this.onDelete,
  });

  final String name;
  final Color color;
  final String start;
  final String end;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_SlotCard> createState() => _SlotCardState();
}

class _SlotCardState extends State<_SlotCard> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: AnimatedOpacity(
          opacity: _pressed ? 0.6 : 1,
          duration: const Duration(milliseconds: 100),
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.start,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: label,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.end,
                        style: TextStyle(fontSize: 14, color: secondary),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    widget.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: label,
                    ),
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    widget.onDelete();
                  },
                  child: const Icon(
                    CupertinoIcons.trash,
                    size: 22,
                    color: CupertinoColors.destructiveRed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}