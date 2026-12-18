import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show FloatingActionButton, Icons, Scaffold, ScaffoldMessenger, SnackBar, Theme, showModalBottomSheet, Colors;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/subject_color.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/confirm_delete.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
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
    final defaultTarget =
        context.read<SettingsBloc>().state.current.defaultTargetPercent;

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
        child: SubjectFormSheet(subject: subject, defaultTarget: defaultTarget,),
      ),
    );
  }

  Future<void> _confirmAndDelete(BuildContext context, Subject subject) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${subject.name}?',
      message: 'Its classes will also be removed from your timetable.',
    );
    if (!confirmed || !context.mounted) return;

    context.read<SubjectsBloc>().add(SubjectDeleted(subject.id));
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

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
        body: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Subjects'),
              backgroundColor: background,
            ),
            BlocBuilder<SubjectsBloc, SubjectsState>(
              builder: (context, state) {
                return switch (state) {
                  SubjectsLoading() => const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                  SubjectsFailure(:final message) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text(message)),
                  ),
                  SubjectsLoaded(:final subjects) => subjects.isEmpty
                      ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(onAdd: () => _openForm(context)),
                  )
                      : SliverPadding(
                    padding: const EdgeInsets.only(top: 8, bottom: 96),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                            (context, index) => _SubjectCard(
                          subject: subjects[index],
                          onTap: () {
                              HapticFeedback.lightImpact();
                              _openForm(
                              context,
                              subject: subjects[index],
                            );
                          },
                          onDelete: () {
                              HapticFeedback.lightImpact();
                              _confirmAndDelete(
                              context,
                              subjects[index],
                            );
                          },
                        ),
                        childCount: subjects.length,
                      ),
                    ),
                  ),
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
            _openForm(context);
          },
          child: const Icon(Icons.add, color: Colors.white,),
        ),
      ),
    );
  }
}

class _SubjectCard extends StatefulWidget {
  const _SubjectCard({required this.subject, required this.onTap, required this.onDelete,});

  final Subject subject;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  State<_SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<_SubjectCard> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.6 : 1,
          duration: const Duration(milliseconds: 100),
          child: Container(
            padding: const EdgeInsets.all(16),
            // decoration: BoxDecoration(
            //   color: Theme.of(context).colorScheme.onPrimary,
            //   borderRadius: BorderRadius.circular(16),
            // ),
            child: Row(
              children: [
                _SubjectBadge(subject),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.label.resolveFrom(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Target ${subject.requiredPercent}%',
                        style: TextStyle(
                          fontSize: 14,
                          color:
                          CupertinoColors.secondaryLabel.resolveFrom(context),
                        ),
                      ),
                    ],
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: widget.onDelete,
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

class _SubjectBadge extends StatelessWidget {
  const _SubjectBadge(this.subject);

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    final initial = subject.name.isEmpty
        ? '?'
        : String.fromCharCode(subject.name.runes.first).toUpperCase();

    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: subjectColor(context, subject.id),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        initial,
        style: const TextStyle(
          color: CupertinoColors.white,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
    );
  }
}


class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.book,
            size: 48,
            color: CupertinoColors.systemGrey.resolveFrom(context),
          ),
          const SizedBox(height: 12),
          const Text('No subjects yet'),
          CupertinoButton(
            onPressed: onAdd,
            child: const Text('Add your first subject'),
          ),
        ],
      ),
    );
  }
}