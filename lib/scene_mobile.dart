import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SceneView extends StatefulWidget {
  const SceneView({
    super.key,
    required this.index,
    required this.onReady,
    required this.bind,
    required this.onEvent,
  });
  final int index;
  final ValueChanged<String> onEvent;
  final ValueChanged<bool> onReady;
  final ValueChanged<ValueChanged<String>> bind;

  @override
  State<SceneView> createState() => _SceneViewState();
}

class _SceneViewState extends State<SceneView> {
  WebViewController? controller;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) initScene();
    });
  }

  void fail() {
    if (mounted) widget.onReady(false);
  }

  Future<void> initScene() async {
    if (defaultTargetPlatform != TargetPlatform.android ||
        WebViewPlatform.instance == null) {
      fail();
      return;
    }
    try {
      final view = WebViewController();
      await view.setJavaScriptMode(JavaScriptMode.unrestricted);
      await view.setBackgroundColor(
        widget.index == -1 ? Colors.transparent : const Color(0xff082f36),
      );
      await view.addJavaScriptChannel(
        'AtlasChannel',
        onMessageReceived: (msg) {
          if (!mounted) return;
          if (msg.message == 'ready' || msg.message == 'error') {
            widget.onReady(msg.message == 'ready');
          } else {
            widget.onEvent(msg.message);
          }
        },
      );
      await view.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              request.url.startsWith(
                'file:///android_asset/flutter_assets/assets/scene/',
              )
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (_) async {
            if (!mounted) return;
            try {
              await view.runJavaScript('window.startAtlas(${widget.index})');
            } catch (_) {
              fail();
            }
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true) fail();
          },
        ),
      );
      if (!mounted) return;
      widget.bind((command) async {
        try {
          await view.runJavaScript(
            'window.atlasCommand(${jsonEncode(command)})',
          );
        } catch (_) {
          fail();
        }
      });
      setState(() => controller = view);
      await view.loadFlutterAsset('assets/scene/index.html');
    } catch (_) {
      fail();
    }
  }

  @override
  Widget build(BuildContext context) => controller == null
      ? const SizedBox.expand()
      : WebViewWidget(
          controller: controller!,
          gestureRecognizers: widget.index == -1
              ? const {}
              : {Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new)},
        );
}
