import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'subjects_cubit.dart';
import 'subjects_state.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BlocProvider(
        create: (_) => SubjectsCubit()..loadSubjects(),
        child: const SubjectsPage(),
      ),
    );
  }
}

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subjects')),
      body: BlocBuilder<SubjectsCubit, SubjectsState>(
        builder: (context, state) {
          return switch (state) {
            SubjectsLoading() =>
            const Center(child: CircularProgressIndicator()),
            SubjectsFailure(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<SubjectsCubit>().loadSubjects(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            SubjectsLoaded(:final subjects) => ListView.builder(
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                return ListTile(
                  title: Text(subject.name),
                  subtitle: Text('${subject.attended} / ${subject.total}'),
                  trailing:
                  Text('${subject.percentage.toStringAsFixed(0)}%'),
                );
              },
            ),
          };
        },
      ),
    );
  }
}