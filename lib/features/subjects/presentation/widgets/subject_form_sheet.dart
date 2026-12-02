import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/validation_exception.dart';
import '../../domain/entities/subject.dart';
import '../../domain/validators/subject_validator.dart';
import '../bloc/subjects_bloc.dart';
import '../bloc/subjects_event.dart';

class SubjectFormSheet extends StatefulWidget {
  const SubjectFormSheet({super.key, this.subject});

  /// If null, the form adds a new subject. Otherwise it edits this one.
  final Subject? subject;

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
    _percent = (widget.subject?.requiredPercent ?? 75)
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit subject' : 'New subject',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Subject name',
                border: OutlineInputBorder(),
              ),
              validator: _validateName,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 24),
            Text('Required attendance: ${_percent.round()}%'),
            Slider(
              value: _percent,
              min: 50,
              max: 95,
              divisions: 9,
              label: '${_percent.round()}%',
              onChanged: (value) => setState(() => _percent = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Save changes' : 'Add subject'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}