import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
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

  String _formatTime(BuildContext context, int minutes) {
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60)
        .format(context);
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
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: SlotFormSheet(
          subjects: loaded.subjects,
          initialWeekday: _selectedDay,
          slot: slot,
        ),
      ),
    );
  }

  Widget _buildDay(BuildContext context, TimetableLoaded loaded) {
    final daySlots = loaded.slotsOn(_selectedDay);

    if (daySlots.isEmpty) {
      return Center(
        child: Text('No classes on ${_dayNames[_selectedDay - 1]}'),
      );
    }

    return ListView.builder(
      itemCount: daySlots.length,
      itemBuilder: (context, index) {
        final slot = daySlots[index];
        return ListTile(
          onTap: () => _openForm(context, loaded, slot: slot),
          leading: const Icon(Icons.schedule),
          title: Text(loaded.subjectNameOf(slot.subjectId)),
          subtitle: Text(
            '${_formatTime(context, slot.startMinutes)} – '
                '${_formatTime(context, slot.endMinutes)}',
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () =>
                context.read<TimetableBloc>().add(SlotDeleted(slot.id)),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
        appBar: AppBar(title: const Text('TimeTable')),
        body: Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: 7,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final weekday = index + 1;
                  return ChoiceChip(
                    label: Text(_dayNames[index]),
                    selected: _selectedDay == weekday,
                    onSelected: (_) => setState(() => _selectedDay = weekday),
                  );
                },
              ),
            ),
            Expanded(
              child: BlocBuilder<TimetableBloc, TimetableState>(
                builder: (context, state) {
                  return switch (state) {
                    TimetableLoading() =>
                    const Center(child: CircularProgressIndicator()),
                    TimetableFailure(:final message) =>
                        Center(child: Text(message)),
                    TimetableLoaded loaded => _buildDay(context, loaded),
                  };
                },
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            final state = context.read<TimetableBloc>().state;
            if (state is TimetableLoaded) _openForm(context, state);
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}