import 'package:attendance_tracker/core/theme/app_colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Scaffold, ScaffoldMessenger, SnackBar, Theme;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../domain/entities/app_settings.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

String _themeLabel(AppThemeMode mode) {
  return switch (mode) {
    AppThemeMode.system => 'Match phone',
    AppThemeMode.light => 'Light',
    AppThemeMode.dark => 'Dark',
  };
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
      current is SettingsLoaded && current.feedback != null,
      listener: (context, state) {
        final feedback = (state as SettingsLoaded).feedback!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(feedback.message)));
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Settings'),
              backgroundColor: background,
            ),
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                return switch (state) {
                  SettingsLoading() => const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CupertinoActivityIndicator()),
                    ),
                  ),
                  SettingsFailure(:final message) => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Center(child: Text(message)),
                    ),
                  ),
                  SettingsLoaded(:final settings) => SliverToBoxAdapter(
                    child: _SettingsContent(settings: settings),
                  ),
                };
              },
            ),
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 24, bottom: 24),
                  child: _VersionFooter(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader('APPEARANCE'),
        _ThemeRow(selected: settings.themeMode),
        const SizedBox(height: 24),
        const _SectionHeader('NEW SUBJECTS'),
        _TargetRow(percent: settings.defaultTargetPercent),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Text(
            'Used when you add a new subject. '
                'Existing subjects keep their own target.',
            style: TextStyle(fontSize: 13, color: secondary),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({required this.selected});

  final AppThemeMode selected;

  void _openPicker(BuildContext context) {
    final bloc = context.read<SettingsBloc>();

    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        title: const Text('Theme'),
        actions: [
          for (final option in AppThemeMode.values)
            CupertinoActionSheetAction(
              isDefaultAction: option == selected,
              onPressed: () {
                Navigator.of(popupContext).pop();
                if (option != selected) {
                  HapticFeedback.selectionClick();
                  bloc.add(ThemeModeChanged(option));
                }
              },
              child: Text(
                option == selected
                    ? '${_themeLabel(option)}  ✓'
                    : _themeLabel(option),
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(popupContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openPicker(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 0.5,
              color: CupertinoColors.separator.resolveFrom(context),
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Theme',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: AppColors.labelGreen.resolveFrom(context),
                ),
              ),
            ),
            Text(
              _themeLabel(selected),
              style: TextStyle(
                fontSize: 17,
                color: CupertinoColors.secondaryLabel.resolveFrom(context),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: CupertinoColors.tertiaryLabel.resolveFrom(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetRow extends StatefulWidget {
  const _TargetRow({required this.percent});

  final int percent;

  @override
  State<_TargetRow> createState() => _TargetRowState();
}

class _TargetRowState extends State<_TargetRow> {
  late double _value = widget.percent.clamp(50, 95).toDouble();

  @override
  void didUpdateWidget(covariant _TargetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percent != widget.percent) {
      _value = widget.percent.clamp(50, 95).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Default target',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppColors.labelGreen.resolveFrom(context),
                  ),
                ),
              ),
              Text(
                '${_value.round()}%',
                style: TextStyle(
                  fontSize: 17,
                  color: CupertinoColors.label.resolveFrom(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          CupertinoSlider(
            value: _value,
            min: 50,
            max: 95,
            divisions: 9,
            onChanged: (value) {
              if (value.round() != _value.round()) {
                HapticFeedback.selectionClick();
              }
              setState(() => _value = value);
            },
            onChangeEnd: (value) => context
                .read<SettingsBloc>()
                .add(DefaultTargetChanged(value.round())),
          ),
        ],
      ),
    );
  }
}

class _VersionFooter extends StatefulWidget {
  const _VersionFooter();

  @override
  State<_VersionFooter> createState() => _VersionFooterState();
}

class _VersionFooterState extends State<_VersionFooter> {
  static const _appName = 'Bunkd';

  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;

        final String versionText;
        if (snapshot.hasError) {
          versionText = 'Version unavailable';
        } else if (info == null) {
          versionText = ' ';
        } else {
          versionText = 'Version ${info.version} (${info.buildNumber})';
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _appName,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: secondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              versionText,
              style: TextStyle(fontSize: 13, color: secondary),
            ),
          ],
        );
      },
    );
  }
}