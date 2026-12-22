import 'dart:io';

import 'package:file_selector/file_selector.dart' show openFile;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Scaffold, ScaffoldMessenger, SnackBar, Theme;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/confirm_delete.dart';
import '../../../backup/presentation/bloc/backup_bloc.dart';
import '../../../backup/presentation/bloc/backup_event.dart';
import '../../../backup/presentation/bloc/backup_state.dart';
import '../../../backup/presentation/save_backup_to_device.dart';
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

enum _ExportAction { save, share }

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
        const SizedBox(height: 24),
        const _SectionHeader('YOUR DATA'),
        const _DataSection(),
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

class _DataSection extends StatelessWidget {
  const _DataSection();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BackupBloc>(),
      child: const _DataRows(),
    );
  }
}

class _DataRows extends StatefulWidget {
  const _DataRows();

  @override
  State<_DataRows> createState() => _DataRowsState();
}

class _DataRowsState extends State<_DataRows> {
  final _backupRowKey = GlobalKey();

  _ExportAction? _pending;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _chooseBackupAction() {
    final bloc = context.read<BackupBloc>();

    void start(BuildContext popupContext, _ExportAction action) {
      Navigator.of(popupContext).pop();
      _pending = action;
      bloc.add(const BackupExportRequested());
    }

    showCupertinoModalPopup<void>(
      context: context,
      builder: (popupContext) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => start(popupContext, _ExportAction.save),
            child: const Text('Save to this phone'),
          ),
          CupertinoActionSheetAction(
            onPressed: () => start(popupContext, _ExportAction.share),
            child: const Text('Share…'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(popupContext).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _save(BackupExportReady ready) async {
    try {
      final saved = await saveBackupToDevice(
        fileName: ready.fileName,
        json: ready.json,
      );
      if (saved && mounted) _showMessage('Backup saved');
    } catch (_) {
      if (mounted) _showMessage('Could not save the backup. Please try again.');
    }
  }

  Future<void> _share(BackupExportReady ready) async {
    try {
      // iPad needs to know where to anchor the share sheet.
      final box =
      _backupRowKey.currentContext?.findRenderObject() as RenderBox?;
      final origin =
      box == null ? null : box.localToGlobal(Offset.zero) & box.size;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${ready.fileName}');
      await file.writeAsString(ready.json);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          title: 'Bunkd backup',
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (mounted) {
        _showMessage('Could not open the share sheet. Please try again.');
      }
    }
  }

  Future<void> _restore() async {
    final bloc = context.read<BackupBloc>();

    final file = await openFile();
    if (file == null) return;

    final String text;
    try {
      text = await file.readAsString();
    } catch (_) {
      if (mounted) _showMessage("That file couldn't be read");
      return;
    }

    if (!mounted) return;
    final confirmed = await confirmDelete(
      context,
      title: 'Replace your data?',
      message: 'Everything on this phone will be replaced with the contents '
          "of this backup. This can't be undone.",
      confirmLabel: 'Replace',
    );
    if (!confirmed) return;

    bloc.add(BackupImportRequested(text));
  }

  void _showCloudInfo() {
    showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: const Text('Cloud sync is coming'),
        content: const Text(
          'Automatic backup and syncing across your devices is planned as a '
              'Pro feature. Until then, use Back up my data to keep your '
              'attendance safe.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);

    return BlocListener<BackupBloc, BackupState>(
      listener: (context, state) {
        if (state is BackupExportReady) {
          final action = _pending;
          _pending = null;
          if (action == _ExportAction.save) {
            _save(state);
          } else {
            _share(state);
          }
        } else if (state is BackupImportDone) {
          _showMessage(state.message.message);
        } else if (state is BackupFailed) {
          _showMessage(state.message.message);
        }
      },
      child: BlocBuilder<BackupBloc, BackupState>(
        builder: (context, state) {
          final working = state is BackupWorking;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ActionRow(
                key: _backupRowKey,
                label: 'Back up my data',
                onTap: working ? null : _chooseBackupAction,
              ),
              _ActionRow(
                label: 'Restore from backup',
                onTap: working ? null : _restore,
              ),
              _ActionRow(
                label: 'Cloud sync',
                value: 'Coming soon',
                onTap: _showCloudInfo,
              ),
              if (working)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Center(child: CupertinoActivityIndicator()),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Text(
                  'Your data lives only on this phone. Make a backup before '
                      'you uninstall the app or change phones.',
                  style: TextStyle(fontSize: 13, color: secondary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
  });

  final String label;
  final VoidCallback? onTap;

  /// Small grey text before the arrow, like "Coming soon".
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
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
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppColors.labelGreen.resolveFrom(context),
                  ),
                ),
              ),
              if (value != null) ...[
                Text(
                  value!,
                  style: TextStyle(
                    fontSize: 17,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Icon(
                CupertinoIcons.chevron_forward,
                size: 16,
                color: CupertinoColors.tertiaryLabel.resolveFrom(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}