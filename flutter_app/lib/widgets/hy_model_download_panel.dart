import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../reference/reference_widgets.dart';
import '../translation/hy_model_manager.dart';

/// "1.13 GB", "640 MB".
String formatModelBytes(int bytes) => bytes >= 1000 * 1000 * 1000
    ? '${(bytes / 1e9).toStringAsFixed(2)} GB'
    : '${(bytes / 1e6).round()} MB';

/// Offline translation setup shown in the translator while the Play-delivered
/// model is not ready. Nothing downloads until the user taps Download.
class HyModelDownloadPanel extends StatefulWidget {
  final HyModelManager manager;

  /// Called once the model becomes ready, so the translator can enable input.
  final VoidCallback onReady;
  const HyModelDownloadPanel({
    super.key,
    required this.manager,
    required this.onReady,
  });

  /// The published model size, used until Play reports the exact value.
  static const fallbackBytes = 1133080448;

  /// Free space needed beyond the download for installation.
  static const storageBytes = 1250 * 1000 * 1000;
  @override
  State<HyModelDownloadPanel> createState() => _HyModelDownloadPanelState();
}

class _HyModelDownloadPanelState extends State<HyModelDownloadPanel> {
  bool later = false;
  bool wasReady = false;

  HyModelManager get manager => widget.manager;

  @override
  void initState() {
    super.initState();
    manager.addListener(changed);
    // Re-read the real state on every visit; never trust a cached path.
    manager.refresh();
  }

  @override
  void didUpdateWidget(covariant HyModelDownloadPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.manager != manager) {
      oldWidget.manager.removeListener(changed);
      manager.addListener(changed);
    }
  }

  @override
  void dispose() {
    manager.removeListener(changed);
    super.dispose();
  }

  void changed() {
    final ready = manager.current.ready;
    if (ready && !wasReady) widget.onReady();
    wasReady = ready;
  }

  String failure(BuildContext context, HyModelState state) {
    final error = state.error ?? '';
    if (error.contains('NETWORK')) return uiKey(context, 'hyDlFailNetwork');
    if (error.contains('STORAGE')) {
      return uiKey(
        context,
        'hyDlFailStorage',
        args: [formatModelBytes(HyModelDownloadPanel.storageBytes)],
      );
    }
    if (const {
      'APP_UNAVAILABLE',
      'PACK_UNAVAILABLE',
      'API_NOT_AVAILABLE',
      'APP_NOT_OWNED',
      'PLAY_STORE_NOT_FOUND',
    }.contains(error)) {
      return uiKey(context, 'hyDlFailPlay');
    }
    return uiKey(context, 'hyDlFailed');
  }

  Widget button(
    String key,
    String label,
    VoidCallback? onTap, {
    bool primary = true,
  }) => RButton(
    key: ValueKey(key),
    color: primary ? R.teal : Colors.white,
    border: primary ? null : R.outline,
    onTap: onTap,
    child: Rt(
      label,
      raw: true,
      size: 14,
      color: primary ? Colors.white : R.teal,
      align: TextAlign.center,
    ),
  );

  Widget fact(String icon, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      children: [
        Ri(icon, size: 16, color: R.teal),
        const SizedBox(width: 8),
        Expanded(child: Rt(text, raw: true, size: 13, weight: FontWeight.w500)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: manager,
    builder: (context, _) {
      final state = manager.current;
      if (!manager.downloadable ||
          state.ready ||
          state.phase == HyModelPhase.checking) {
        return const SizedBox.shrink();
      }
      final total = state.totalBytes > 0
          ? state.totalBytes
          : HyModelDownloadPanel.fallbackBytes;
      final idle = const {
        HyModelPhase.notInstalled,
        HyModelPhase.canceled,
        HyModelPhase.failed,
      }.contains(state.phase);
      if (later && idle) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: Rt(
                  uiKey(context, 'hyDlNeedModelShort'),
                  raw: true,
                  size: 13,
                  color: R.muted,
                ),
              ),
              TextButton(
                key: const ValueKey('hy-download-reopen'),
                onPressed: () => setState(() => later = false),
                child: Rt(
                  uiKey(context, 'hyDlDownload'),
                  raw: true,
                  size: 13,
                  color: R.teal,
                ),
              ),
            ],
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: RSurface(
          key: const ValueKey('hy-download-panel'),
          color: const Color(0xfffffdf8),
          border: R.line,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Ri('download', size: 22, color: R.teal),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Rt(
                      uiKey(context, 'hyDlPrepTitle'),
                      raw: true,
                      size: 17,
                      weight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (idle) ...[
                Rt(
                  uiKey(
                    context,
                    'hyDlPrepBody',
                    args: [formatModelBytes(total)],
                  ),
                  raw: true,
                  size: 14,
                  weight: FontWeight.w500,
                ),
                fact(
                  'download',
                  uiKey(
                    context,
                    'hyDlPrepSize',
                    args: [formatModelBytes(total)],
                  ),
                ),
                fact('globe', uiKey(context, 'hyDlPrepWifi')),
                fact(
                  'storage',
                  uiKey(
                    context,
                    'hyDlPrepStorage',
                    args: [formatModelBytes(HyModelDownloadPanel.storageBytes)],
                  ),
                ),
                fact('check', uiKey(context, 'hyDlPrepOffline')),
                if (state.phase == HyModelPhase.failed ||
                    state.phase == HyModelPhase.canceled)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(
                      liveRegion: true,
                      child: Rt(
                        state.phase == HyModelPhase.canceled
                            ? uiKey(context, 'hyDlCanceled')
                            : failure(context, state),
                        key: const ValueKey('hy-download-error'),
                        raw: true,
                        size: 13,
                        color: R.red,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: button(
                        'hy-download-later',
                        uiKey(context, 'hyDlLater'),
                        () => setState(() => later = true),
                        primary: false,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: button(
                        'hy-download-start',
                        uiKey(
                          context,
                          state.phase == HyModelPhase.failed
                              ? 'hyDlRetry'
                              : 'hyDlDownload',
                        ),
                        manager.download,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Semantics(
                  liveRegion: true,
                  child: Rt(
                    switch (state.phase) {
                      HyModelPhase.downloading => uiKey(
                        context,
                        'hyDlDownloading',
                        args: [
                          formatModelBytes(state.bytesDownloaded),
                          formatModelBytes(total),
                        ],
                      ),
                      HyModelPhase.installing => uiKey(
                        context,
                        'hyDlInstalling',
                      ),
                      HyModelPhase.waitingForWifi => uiKey(
                        context,
                        'hyDlWaitingWifi',
                      ),
                      HyModelPhase.requiresConfirmation => uiKey(
                        context,
                        'hyDlNeedsConfirm',
                      ),
                      _ => uiKey(context, 'hyDlPreparing'),
                    },
                    key: const ValueKey('hy-download-status'),
                    raw: true,
                    size: 14,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    key: const ValueKey('hy-download-progress'),
                    value: state.phase == HyModelPhase.downloading
                        ? state.progress
                        : null,
                    minHeight: 6,
                    color: R.teal,
                    backgroundColor: R.tealSoft,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.phase == HyModelPhase.waitingForWifi ||
                    state.phase == HyModelPhase.requiresConfirmation) ...[
                  button(
                    'hy-download-confirm',
                    uiKey(context, 'hyDlContinue'),
                    manager.confirm,
                  ),
                  const SizedBox(height: 8),
                ],
                if (state.phase != HyModelPhase.installing)
                  button(
                    'hy-download-cancel',
                    uiKey(context, 'hyDlCancel'),
                    manager.cancel,
                    primary: false,
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
