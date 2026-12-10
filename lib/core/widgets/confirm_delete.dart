import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

Future<bool> confirmDelete(
    BuildContext context, {
      required String title,
      required String message,
    }) async {
  final result = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(dialogContext).pop(false);
          },
          child: const Text('Cancel'),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(dialogContext).pop(true);
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}