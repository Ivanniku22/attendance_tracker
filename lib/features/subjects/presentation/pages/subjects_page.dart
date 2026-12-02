import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/entities/subject.dart';
import '../bloc/subjects_bloc.dart';
import '../bloc/subjects_event.dart';
import '../bloc/subjects_state.dart';
import '../widgets/subject_form_sheet.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsBloc>()..add(const SubjectsStarted()),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  void _openForm(BuildContext context, {Subject? subject}) {
    final bloc = context.read<SubjectsBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: SubjectFormSheet(subject: subject),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubjectsBloc, SubjectsState>(
      listenWhen: (previous, current) =>
      current is SubjectsLoaded && current.feedback != null,
      listener: (context, state) {
        final feedback = (state as SubjectsLoaded).feedback!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(feedback.message)));
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Subjects')),
        body: BlocBuilder<SubjectsBloc, SubjectsState>(
          builder: (context, state) {
            return switch (state) {
              SubjectsLoading() =>
              const Center(child: CircularProgressIndicator()),
              SubjectsFailure(:final message) =>
                  Center(child: Text(message)),
              SubjectsLoaded(:final subjects) => subjects.isEmpty
                  ? const _EmptyState()
                  : ListView.builder(
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  final subject = subjects[index];
                  return ListTile(
                    onTap: () => _openForm(context, subject: subject),
                    title: Text(subject.name),
                    subtitle: Text('Target ${subject.requiredPercent}%'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => context
                          .read<SubjectsBloc>()
                          .add(SubjectDeleted(subject.id)),
                    ),
                  );
                },
              ),
            };
          },
        ),
        // TEMPORARY: adds a dummy subject so we can test. Replaced by a real form next.
        floatingActionButton: FloatingActionButton(
          onPressed: () => _openForm(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.menu_book_outlined, size: 48),
          const SizedBox(height: 12),
          Text(
            'No subjects yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}