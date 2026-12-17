import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../../../core/widgets/confirm_delete.dart';
import '../../domain/entities/subject.dart';
import '../../domain/validators/subject_validator.dart';
import '../bloc/subjects_bloc.dart';
import '../bloc/subjects_event.dart';

class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({super.key, this.subject, this.defaultTarget = 75});

  /// If null, the form adds a new subject. Otherwise it edits this one.
  final Subject? subject;

  /// The target a new subject starts with (comes from Settings).
  final int defaultTarget;

  @override
  State<SubjectFormSheet> createState() => _SubjectFormSheetState();
}

class _SubjectFormSheetState extends State<SubjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late double _percent;

  bool get _isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject?.name);
    _percent = (widget.subject?.requiredPercent ?? widget.defaultTarget)
        .clamp(50, 95)
        .toDouble();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    try {
      SubjectValidator.validate(
        name: value ?? '',
        requiredPercent: _percent.round(),
      );
      return null;
    } on ValidationException catch (e) {
      return e.message;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final bloc = context.read<SubjectsBloc>();
    if (_isEditing) {
      bloc.add(
        SubjectUpdated(
          widget.subject!.copyWith(
            name: _nameController.text,
            requiredPercent: _percent.round(),
          ),
        ),
      );
    } else {
      bloc.add(
        SubjectAdded(
          name: _nameController.text,
          requiredPercent: _percent.round(),
        ),
      );
    }
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final subject = widget.subject!;
    final confirmed = await confirmDelete(
      context,
      title: 'Delete ${subject.name}?',
      message: 'Its classes will also be removed from your timetable.',
    );
    if (!confirmed || !mounted) return;

    context.read<SubjectsBloc>().add(SubjectDeleted(subject.id));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = CupertinoTheme.of(context).textTheme.navTitleTextStyle;
    final labelStyle = TextStyle(
      color: const Color(0xFF0B7A75),
      fontWeight: FontWeight.w500,
    );
    Widget label(String text) => SizedBox(
      width: 100,
      child: Text(text, style: labelStyle),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  CupertinoButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cancel'),
                  ),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Edit Subject' : 'New Subject',
                      textAlign: TextAlign.center,
                      style: titleStyle,
                    ),
                  ),
                  CupertinoButton(
                    onPressed: _submit,
                    child: Text(
                      _isEditing ? 'Save' : 'Add',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            CupertinoFormSection.insetGrouped(
              children: [
                CupertinoTextFormFieldRow(
                  controller: _nameController,
                  prefix: label('Name'),
                  placeholder: 'e.g. Physics',
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  validator: _validateName,
                  onFieldSubmitted: (_) {
                    HapticFeedback.lightImpact();
                    _submit();
                  },
                ),
                CupertinoFormRow(
                  prefix: label('Required'),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoSlider(
                          value: _percent,
                          min: 50,
                          max: 95,
                          divisions: 9,
                          onChanged: (value) {
                            HapticFeedback.mediumImpact();
                            setState(() => _percent = value);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${_percent.round()}%',
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (_isEditing)
              CupertinoButton(
                onPressed: (){
                  HapticFeedback.lightImpact();
                  _delete();
                },
                child: const Text(
                  'Delete Subject',
                  style: TextStyle(color: CupertinoColors.destructiveRed),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}