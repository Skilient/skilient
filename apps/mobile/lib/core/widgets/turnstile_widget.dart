import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../providers.dart';
import '../theme/skilient_theme.dart';
import 'skilient_button.dart';

/// Builder signature for [SkilientTurnstileWidget] so headless widget tests can
/// override [turnstileBuilderProvider] without touching platform WebView APIs.
typedef TurnstileWidgetBuilder = Widget Function(
  BuildContext context, {
  required String action,
  required ValueChanged<String?> onTokenChanged,
  required int resetCounter,
});

/// Overridable provider supplying the Turnstile widget implementation.
final turnstileBuilderProvider = Provider<TurnstileWidgetBuilder>(
  (ref) => _defaultTurnstileBuilder,
);

Widget _defaultTurnstileBuilder(
  BuildContext context, {
  required String action,
  required ValueChanged<String?> onTokenChanged,
  required int resetCounter,
}) {
  return _WebViewTurnstileWidget(
    action: action,
    onTokenChanged: onTokenChanged,
    resetCounter: resetCounter,
  );
}

/// Genuine Cloudflare Turnstile verification box hosted on Skilient's real origin
/// (`$apiBaseUrl/api/mobile/turnstile?theme=dark|light&action=<action>`).
///
/// Increment [resetCounter] whenever a single-use token is consumed or rejected
/// to obtain a fresh Turnstile challenge.
class SkilientTurnstileWidget extends ConsumerWidget {
  const SkilientTurnstileWidget({
    super.key,
    required this.action,
    required this.onTokenChanged,
    this.resetCounter = 0,
  });

  final String action;
  final ValueChanged<String?> onTokenChanged;
  final int resetCounter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final builder = ref.watch(turnstileBuilderProvider);
    return builder(
      context,
      action: action,
      onTokenChanged: onTokenChanged,
      resetCounter: resetCounter,
    );
  }
}

class _WebViewTurnstileWidget extends ConsumerStatefulWidget {
  const _WebViewTurnstileWidget({
    required this.action,
    required this.onTokenChanged,
    required this.resetCounter,
  });

  final String action;
  final ValueChanged<String?> onTokenChanged;
  final int resetCounter;

  @override
  ConsumerState<_WebViewTurnstileWidget> createState() =>
      _WebViewTurnstileWidgetState();
}

class _WebViewTurnstileWidgetState
    extends ConsumerState<_WebViewTurnstileWidget> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _hasError = false;
  bool _initialized = false;
  String? _loadedTheme;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'SkilientTurnstile',
        onMessageReceived: _handleJsMessage,
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _loading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (_) {
            if (mounted) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _loading = false;
                _hasError = true;
              });
              widget.onTokenChanged(null);
            }
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            final apiHost = Uri.parse(ref.read(apiConfigProvider).apiBaseUrl).host;
            final host = uri.host.toLowerCase();
            final allowed = host == apiHost.toLowerCase() ||
                host == 'challenges.cloudflare.com' ||
                host.endsWith('.cloudflare.com');
            return allowed
                ? NavigationDecision.navigate
                : NavigationDecision.prevent;
          },
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = context.skl.isDark ? 'dark' : 'light';
    if (!_initialized || _loadedTheme != theme) {
      _initialized = true;
      _loadedTheme = theme;
      _loadWidget(theme);
    }
  }

  @override
  void didUpdateWidget(covariant _WebViewTurnstileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetCounter != widget.resetCounter ||
        oldWidget.action != widget.action) {
      final theme = context.skl.isDark ? 'dark' : 'light';
      _loadedTheme = theme;
      _loadWidget(theme);
    }
  }

  void _loadWidget(String theme) {
    final baseUrl = ref.read(apiConfigProvider).apiBaseUrl;
    final uri = Uri.parse('$baseUrl/api/mobile/turnstile').replace(
      queryParameters: {
        'theme': theme,
        'action': widget.action,
        'r': '${widget.resetCounter}',
      },
    );
    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
      });
    }
    widget.onTokenChanged(null);
    _controller.loadRequest(uri);
  }

  void _handleJsMessage(JavaScriptMessage message) {
    if (!mounted) return;
    final raw = message.message.trim();
    if (raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final type = decoded['type']?.toString();
        final value = decoded['value']?.toString();
        if (type == 'token' && value != null && value.isNotEmpty) {
          setState(() {
            _loading = false;
            _hasError = false;
          });
          widget.onTokenChanged(value);
          return;
        }
        if (type == 'expired') {
          widget.onTokenChanged(null);
          return;
        }
        if (type == 'error') {
          setState(() {
            _loading = false;
            _hasError = true;
          });
          widget.onTokenChanged(null);
          return;
        }
      }
    } catch (_) {
      // Also support plain raw token strings if posted directly.
      if (raw.length >= 20 && !raw.startsWith('{')) {
        setState(() {
          _loading = false;
          _hasError = false;
        });
        widget.onTokenChanged(raw);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.skl;
    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: c.surfaceSunk,
        borderRadius: SkilientRadii.wellBorder,
        border: Border.all(color: c.glassBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: _hasError
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(SkilientIcons.warning, size: 18, color: c.errorInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Verification check could not load.',
                      style: context.sklText.bodySmall?.copyWith(color: c.ink),
                    ),
                  ),
                  SkilientButton(
                    label: 'Reload',
                    size: SkilientButtonSize.compact,
                    variant: SkilientButtonVariant.secondary,
                    onPressed: () =>
                        _loadWidget(context.skl.isDark ? 'dark' : 'light'),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                Positioned.fill(child: WebViewWidget(controller: _controller)),
                if (_loading)
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: c.accentFill,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Loading verification...',
                          style: context.sklText.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
