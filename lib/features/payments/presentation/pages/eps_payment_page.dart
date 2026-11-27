import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/config/app_config.dart';
import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';

/// EPS's payment page in a WebView.
///
/// Closes itself once EPS sends the customer back to our server's return
/// page, or when the customer leaves. Either way the caller then asks the
/// server how the payment went; this page never decides that.
class EpsPaymentPage extends StatefulWidget {
  const EpsPaymentPage({super.key, required this.url});

  final String url;

  @override
  State<EpsPaymentPage> createState() => _EpsPaymentPageState();
}

class _EpsPaymentPageState extends State<EpsPaymentPage> {
  late final WebViewController _controller;
  final _progress = ValueNotifier<int>(0);
  bool _closed = false;

  static final String _returnPrefix =
      '${AppConfig.instance.baseUrl}${ApiEndpoints.epsReturnPath}';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) => _progress.value = progress,
          onNavigationRequest: _onNavigationRequest,
          // Let the return page load fully: loading it is what confirms the
          // payment with EPS fastest. Close only afterwards.
          onPageFinished: (url) {
            if (url.startsWith(_returnPrefix)) _close();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  /// Web pages load here; anything else leaves the WebView.
  ///
  /// * Our deep link means EPS is done: close, and the caller asks the
  ///   server how it went. The link itself carries nothing we trust.
  /// * Other app links (a wallet app, `intent://`, `tel:`) open outside,
  ///   since a WebView cannot.
  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final url = request.url;
    if (url.startsWith(ApiEndpoints.paymentDeepLink)) {
      _close();
      return NavigationDecision.prevent;
    }
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme == 'http' || uri.scheme == 'https') {
      return NavigationDecision.navigate;
    }
    if (uri.scheme != 'about' && uri.scheme != 'data') {
      unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
      return NavigationDecision.prevent;
    }
    return NavigationDecision.navigate;
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    context.pop();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(context.l10n.payment),
        backgroundColor: context.colors.background,
        foregroundColor: context.colors.textPrimary,
        leading: IconButton(icon: const Icon(Icons.close), onPressed: _close),
      ),
      body: Column(
        children: [
          ValueListenableBuilder<int>(
            valueListenable: _progress,
            builder: (context, progress, _) => progress < 100
                ? LinearProgressIndicator(
                    value: progress / 100,
                    color: context.colors.primary,
                    backgroundColor: context.colors.bgTertiary,
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
