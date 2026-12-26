import 'dart:async';
import 'dart:ui' show SemanticsValidationResult;

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

class PUpload extends StatefulWidget {
  const PUpload({
    super.key,
    required this.request,
    this.multiple = false,
    this.disabled = false,
    this.accept,
    this.maxSize,
  });
  final Future<void> Function(XFile file, Future<void> cancelled) request;
  final bool multiple, disabled;
  final String? accept;
  final int? maxSize;
  @override
  State<PUpload> createState() => _UploadState();
}

enum _UploadStatus { pending, uploading, success, failure, cancelled }

typedef _Problem = String Function(PuniyuLocalizations);

class _Entry {
  _Entry(this.file);
  final XFile file;
  _UploadStatus status = _UploadStatus.pending;
  Completer<void>? active;
  final action = FocusNode(), dismiss = FocusNode();
  void dispose() {
    active?.complete();
    action.dispose();
    dismiss.dispose();
  }
}

bool _accepts(XFile file, List<String> rules) {
  if (rules.isEmpty) return true;
  final name = file.name.toLowerCase();
  final type = file.mimeType?.toLowerCase();
  final mime =
      type == null || type.isEmpty || type == 'application/octet-stream'
      ? const {
              'png': 'image/png',
              'jpg': 'image/jpeg',
              'jpeg': 'image/jpeg',
              'gif': 'image/gif',
              'webp': 'image/webp',
              'bmp': 'image/bmp',
              'svg': 'image/svg+xml',
              'avif': 'image/avif',
              'heic': 'image/heic',
              'pdf': 'application/pdf',
              'txt': 'text/plain',
              'csv': 'text/csv',
              'json': 'application/json',
              'zip': 'application/zip',
              'mp3': 'audio/mpeg',
              'wav': 'audio/wav',
              'mp4': 'video/mp4',
              'mov': 'video/quicktime',
              'webm': 'video/webm',
            }[name.contains('.') ? name.split('.').last : ''] ??
            ''
      : type;
  return rules.any(
    (rule) => rule.startsWith('.')
        ? name.endsWith(rule)
        : rule.endsWith('/*')
        ? mime.startsWith(rule.substring(0, rule.length - 1))
        : rule == mime,
  );
}

class _UploadState extends State<PUpload> {
  final choose = FocusNode();
  final entries = <_Entry>[];
  List<_Problem> errors = [];
  bool selecting = false;
  int _revision = 0;

  @override
  void didUpdateWidget(PUpload oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled != oldWidget.disabled ||
        widget.multiple != oldWidget.multiple ||
        widget.accept != oldWidget.accept ||
        widget.maxSize != oldWidget.maxSize) {
      _revision++;
    }
  }

  @override
  void dispose() {
    choose.dispose();
    for (final entry in entries) {
      entry.dispose();
    }
    super.dispose();
  }

  Future<void> _select() async {
    if (!mounted || selecting || widget.disabled) return;
    setState(() => selecting = true);
    final problems = <_Problem>[];
    final revision = _revision;
    final added = <XFile>[];
    try {
      final files = widget.multiple
          ? await openFiles()
          : [if (await openFile() case final file?) file];
      if (!mounted || revision != _revision || files.isEmpty) return;
      final accept = widget.accept ?? '';
      final rules = accept
          .toLowerCase()
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      final limit = widget.maxSize;
      final multiple = widget.multiple;
      for (final file in files) {
        if (!mounted || revision != _revision) return;
        if (!_accepts(file, rules)) {
          problems.add(
            (l) => l.t('upload.format', {'name': file.name, 'accept': accept}),
          );
          continue;
        }
        try {
          if (limit != null && await file.length() > limit) {
            problems.add(
              (l) => l.t('upload.size', {'name': file.name, 'size': limit}),
            );
            continue;
          }
        } catch (_) {
          problems.add((l) => l.t('upload.read', {'name': file.name}));
          continue;
        }
        added.add(file);
        if (!multiple) break;
      }
    } catch (_) {
      problems.add((l) => l.t('upload.pickFailed'));
    } finally {
      if (mounted) setState(() => selecting = false);
    }
    if (!mounted || revision != _revision) return;
    setState(() {
      errors = problems;
      if (!widget.multiple && added.isNotEmpty) {
        for (final entry in entries) {
          entry.dispose();
        }
        entries.clear();
      }
      entries.addAll(added.map(_Entry.new));
    });
  }

  Future<void> _upload(_Entry entry) async {
    if (!mounted ||
        !entries.contains(entry) ||
        widget.disabled ||
        entry.active != null ||
        entry.status == _UploadStatus.success)
      return;
    final token = Completer<void>();
    setState(() {
      entry.active = token;
      entry.status = _UploadStatus.uploading;
    });
    var success = true;
    try {
      await widget.request(entry.file, token.future);
    } catch (_) {
      success = false;
    }
    if (!mounted || token.isCompleted || entry.active != token) return;
    if (success && entry.action.hasFocus) entry.dismiss.requestFocus();
    setState(() {
      entry.status = success ? _UploadStatus.success : _UploadStatus.failure;
      entry.active = null;
    });
  }

  void _dismiss(_Entry entry) {
    if (!mounted || widget.disabled || !entries.contains(entry)) return;
    setState(() {
      if (entry.active != null) {
        entry.active!.complete();
        entry.active = null;
        entry.status = _UploadStatus.cancelled;
      } else {
        entries.remove(entry);
        entry.dispose();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.disabled) choose.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = PuniyuLocalizations.of(context);
    final c = Sakura.of(context);
    Widget error(String text) => Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SakuraSpacing.sm,
        vertical: SakuraSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.dangerBackground,
        borderRadius: Sakura.radius,
      ),
      child: Text(text, style: TextStyle(color: c.dangerForeground)),
    );
    return DefaultTextStyle(
      style: Sakura.textStyle(
        context,
        size: SakuraTypography.body.size,
        height: SakuraTypography.body.height,
      ).copyWith(color: c.foreground),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: SakuraSpacing.sm,
        children: [
          Semantics(
            hint: errors.map((problem) => problem(l)).join('\n'),
            validationResult: errors.isEmpty
                ? SemanticsValidationResult.none
                : SemanticsValidationResult.invalid,
            child: Container(
              foregroundDecoration: errors.isEmpty
                  ? null
                  : BoxDecoration(
                      border: Border.all(color: c.dangerForeground),
                      borderRadius: Sakura.radius,
                    ),
              child: PButton(
                focusNode: choose,
                variant: PButtonVariant.secondary,
                disabled:
                    widget.disabled ||
                    (!widget.multiple && entries.any((e) => e.active != null)),
                loading: selecting,
                onPressed: _select,
                child: Text(l.t('upload.choose')),
              ),
            ),
          ),
          for (final message in errors)
            Semantics(liveRegion: true, child: error(message(l))),
          for (final entry in entries)
            Semantics(
              key: ObjectKey(entry),
              container: true,
              liveRegion: true,
              explicitChildNodes: true,
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SakuraSpacing.sm,
                runSpacing: SakuraSpacing.sm,
                children: [
                  Text(entry.file.name),
                  entry.status == _UploadStatus.failure
                      ? error(l.t('upload.${entry.status.name}'))
                      : Text(
                          l.t('upload.${entry.status.name}'),
                          style: TextStyle(color: c.foregroundSecondary),
                        ),
                  if (entry.status != _UploadStatus.success)
                    PButton(
                      focusNode: entry.action,
                      size: PSize.sm,
                      disabled: widget.disabled,
                      loading: entry.active != null,
                      onPressed: () => _upload(entry),
                      child: Text(
                        entry.status == _UploadStatus.failure
                            ? l.t('common.retry')
                            : l.t('upload.upload'),
                        semanticsLabel: l.t(
                          entry.status == _UploadStatus.failure
                              ? 'upload.retryFile'
                              : 'upload.uploadFile',
                          {'name': entry.file.name},
                        ),
                      ),
                    ),
                  PButton(
                    focusNode: entry.dismiss,
                    size: PSize.sm,
                    variant: PButtonVariant.ghost,
                    disabled: widget.disabled,
                    onPressed: () => _dismiss(entry),
                    child: Text(
                      entry.active != null
                          ? l.t('common.cancel')
                          : l.t('common.remove'),
                      semanticsLabel: l.t(
                        entry.active != null
                            ? 'upload.cancelFile'
                            : 'upload.removeFile',
                        {'name': entry.file.name},
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
