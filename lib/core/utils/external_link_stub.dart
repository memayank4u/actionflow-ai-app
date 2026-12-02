import 'package:flutter/services.dart';

void openExternalUrl(String url) {
  Clipboard.setData(ClipboardData(text: url));
}
