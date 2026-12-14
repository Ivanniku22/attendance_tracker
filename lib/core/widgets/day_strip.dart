import 'package:flutter/cupertino.dart';

/// A row of seven days (Mon to Sun): a short name on top, a circle below,
/// and an optional small caption under the circle.
/// The selected day's circle is filled with the theme color.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.values,
    required this.selectedIndex,
    required this.onSelect,
    this.captions,
    this.highlightIndex,
    this.padding = const EdgeInsets.fromLTRB(12, 4, 12, 8),
  });

  /// The seven texts to show inside the circles (Mon first).
  final List<String> values;

  /// Optional seven small texts to show under the circles, like "2 classes".
  final List<String>? captions;

  /// Which day is selected: 0 = Mon ... 6 = Sun.
  final int selectedIndex;

  /// A day to tint when it isn't selected, such as today. Optional.
  final int? highlightIndex;

  final void Function(int index) onSelect;
  final EdgeInsetsGeometry padding;

  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final label = CupertinoColors.label.resolveFrom(context);
    final captions = this.captions;

    return Padding(
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: Column(
                  children: [
                    Text(
                      _names[i],
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == selectedIndex ? accent : null,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        values[i],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: i == selectedIndex
                              ? CupertinoColors.white
                              : (i == highlightIndex ? accent : label),
                        ),
                      ),
                    ),
                    if (captions != null) ...[
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 14,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            captions[i],
                            style: TextStyle(fontSize: 11, color: secondary),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}