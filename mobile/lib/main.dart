import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/app/app.dart';
import 'package:hifzu_mobile/core/widgets/quran_text.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  QuranText.preload();
  runApp(const ProviderScope(child: HifzuApp()));
}
