import 'dart:async';
import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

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
  // Load fresh scene assets on each app launch, but share the same bundle
  // across the atlas and every city opened during this session.
  static final _session = DateTime.now().millisecondsSinceEpoch;

  StreamSubscription<web.MessageEvent>? listener;
  void create(Object element) {
    final frame = element as web.HTMLIFrameElement;
    frame.style
      ..border = '0'
      ..width = '100%'
      ..height = '100%';
    frame.title = widget.index == -1
        ? 'Atlas kerajaan 3D'
        : 'Peta interaktif 3D';
    if (widget.index == -1) {
      frame.style.pointerEvents = 'none';
      frame.tabIndex = -1;
    }
    final origin = web.window.location.origin;
    listener?.cancel();
    listener = web.window.onMessage.listen((e) {
      if (!mounted || e.origin != origin || e.source != frame.contentWindow) {
        return;
      }
      final data = e.data.dartify();
      if (data == 'atlas:ready' || data == 'atlas:error') {
        widget.onReady(data == 'atlas:ready');
      } else if (data is String && data.startsWith('atlas:')) {
        widget.onEvent(data.substring(6));
      }
    });
    widget.bind(
      (cmd) => frame.contentWindow?.postMessage(cmd.toJS, origin.toJS),
    );
    frame.src =
        'assets/assets/scene/index.html?v=$_session&city=${widget.index}';
  }

  @override
  void dispose() {
    listener?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'iframe', onElementCreated: create);
}
