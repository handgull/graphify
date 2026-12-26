import 'package:web/web.dart';

/// Runs [source] in the host page, once per [id].
void injectScript(String id, String source) {
  if (document.getElementById(id) != null) return;
  document.body?.append(
    HTMLScriptElement()
      ..id = id
      ..text = source,
  );
}
