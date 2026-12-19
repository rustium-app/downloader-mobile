import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/store.dart';
import 'speed_picker.dart';
import 'theme.dart';
import 'wheel.dart';
import 'widgets.dart';


/// Speed limit: none, the same limit on each download, or one limit all downloads share.
class LimitsPage extends StatelessWidget {
  const LimitsPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final st = store.settings;
      final value = st.limitValue > 0 ? st.limitValue : 5000000;
      Widget mode(String id, String icon, String title, String sub) {
        final on = st.limitMode == id;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              store.setLimit(mode: id, value: value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                color: on ? Rc.n2.withValues(alpha: 0.07) : Rc.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: on ? Rc.n2.withValues(alpha: 0.55) : Rc.line),
              ),
              child: Row(children: [
                Glyph(icon, size: 19, dim: !on),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: txt(14, weight: FontWeight.w600, color: on ? Rc.text : Rc.soft)),
                    const SizedBox(height: 2),
                    Text(sub, style: txt(12, color: Rc.muted)),
                  ]),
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
        title: 'Speed limit',
        subtitle: 'Keep room for calls and the rest of the phone',
        child: ListView(padding: const EdgeInsets.all(16), children: [
          mode('off', 'zero', 'No limit', 'Downloads go as fast as your networks allow'),
          mode('each', 'file', 'Each download', 'Every download gets the same limit. Change one on its own screen.'),
          mode('all', 'kinds', 'All downloads together', 'One limit that every download shares'),
          if (st.limitMode != 'off') ...[
            const SizedBox(height: 8),
            WheelCard(
              icon: 'speed',
              title: st.limitMode == 'each' ? 'Limit for each download' : 'Limit for all downloads',
              note: 'KB/s or MB/s, the same units as the speeds you see',
              child: SpeedPicker(value: value, allowOff: false, onChanged: (v) => store.setLimit(mode: st.limitMode, value: v)),
            ),
          ],
          const SizedBox(height: 12),
          WheelCard(
            icon: 'upload',
            title: 'Upload limit for torrents',
            note: 'While a torrent downloads, the phone also sends pieces of it to other people. This caps how fast it sends.',
            child: SpeedPicker(value: st.overallUp, fallback: 500000, onChanged: (v) => store.setOverallLimits(up: v)),
          ),
        ]),
      );
    },
  );
}

/// Connections each network opens for a download, 1 to 16.
class ConnectionsPage extends StatelessWidget {
  const ConnectionsPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Connections',
    subtitle: 'Pieces fetched at once',
    child: ListView(padding: const EdgeInsets.all(16), children: [
      Text(
        'A web download is cut into pieces fetched over several connections at once, on every network you use. More can be faster; some servers allow only a few.',
        style: txt(13, color: Rc.soft),
      ),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => WheelCard(
          icon: 'connections',
          title: 'On each network',
          note: '16 in all at most. Running downloads use it when they next reconnect.',
          child: IntWheel(min: 1, max: 16, value: store.settings.connsPerNetwork, title: 'Connections on each network', onChanged: store.setConnsPerNetwork),
        ),
      ),
      const SizedBox(height: 10),
      Text('4 is the starting value.', style: txt(12, color: Rc.muted)),
    ]),
  );
}

/// How many downloads run at the same time, 1 to 10.
class AtOncePage extends StatelessWidget {
  const AtOncePage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Downloads at once',
    subtitle: 'The rest wait their turn',
    child: ListView(padding: const EdgeInsets.all(16), children: [
      Text('Downloads past this number wait in line and start as others finish. Hold a download and choose Force start to skip the line.', style: txt(13, color: Rc.soft)),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => WheelCard(
          icon: 'hourglass',
          title: 'Run at the same time',
          note: 'Changes straight away. Tap the number to type one.',
          child: IntWheel(min: 1, max: 10, value: store.settings.maxActive, title: 'Downloads at once', onChanged: store.setMaxActive),
        ),
      ),
    ]),
  );
}
