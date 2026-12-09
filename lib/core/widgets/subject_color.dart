import 'package:flutter/cupertino.dart';

const _palette = [
  CupertinoColors.systemBlue,
  CupertinoColors.systemPurple,
  CupertinoColors.systemIndigo,
  CupertinoColors.systemTeal,
  CupertinoColors.systemPink,
];

/// The same subject id always gets the same color, everywhere in the app.
Color subjectColor(BuildContext context, String subjectId) {
  final index =
      subjectId.codeUnits.fold<int>(0, (sum, unit) => sum + unit) %
          _palette.length;
  return _palette[index].resolveFrom(context);
}