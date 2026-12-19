import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../model/store.dart';
import 'theme.dart';
import 'widgets.dart';

/// Language: the phone's own first, then every language the app speaks, each in its own name.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final chosen = store.settings.language;
      Widget option(String code, String name) {
        final on = chosen == code;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              store.setLanguage(code);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: on ? Rc.n2.withValues(alpha: 0.07) : Rc.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.55) : Rc.line),
              ),
              child: Row(children: [
                Expanded(
                  child: Text(
                    name,
                    // Each name in its own script, so Chinese and Japanese get their own letter shapes.
                    locale: code.isEmpty ? null : Locale(code),
                    style: txt(14, weight: FontWeight.w600, color: on ? Rc.text : Rc.soft),
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: on ? 1 : 0,
                  child: Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: Rc.n2, boxShadow: [BoxShadow(color: Rc.n2, blurRadius: 8)])),
                ),
              ]),
            ),
          ),
        );
      }

      return PageFrame(
        title: context.l.settingsLanguage,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          option('', context.l.settingsLanguageSystem),
          for (final (code, name) in languages) option(code, name),
        ]),
      );
    },
  );
}
