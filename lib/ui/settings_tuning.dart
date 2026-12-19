import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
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
        title: context.l.settingsSpeedLimit,
        subtitle: context.l.tuningLimitSubtitle,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          mode('off', 'zero', context.l.commonNoLimit, context.l.tuningNoLimitNote),
          mode('each', 'file', context.l.tuningEachTitle, context.l.tuningEachNote),
          mode('all', 'kinds', context.l.tuningAllTitle, context.l.tuningAllNote),
          if (st.limitMode != 'off') ...[
            const SizedBox(height: 8),
            WheelCard(
              icon: 'speed',
              title: st.limitMode == 'each' ? context.l.tuningLimitEach : context.l.tuningLimitAll,
              note: context.l.tuningLimitUnits(context.l.perSecond(context.l.unitKB), context.l.perSecond(context.l.unitMB)),
              child: SpeedPicker(value: value, allowOff: false, onChanged: (v) => store.setLimit(mode: st.limitMode, value: v)),
            ),
          ],
          const SizedBox(height: 12),
          WheelCard(
            icon: 'upload',
            title: context.l.tuningUploadTitle,
            note: context.l.tuningUploadNote,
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
    title: context.l.settingsConnections,
    subtitle: context.l.tuningConnsSubtitle,
    child: ListView(padding: const EdgeInsets.all(16), children: [
      Text(
        context.l.tuningConnsBody,
        style: txt(13, color: Rc.soft),
      ),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => WheelCard(
          icon: 'connections',
          title: context.l.tuningConnsCardTitle,
          note: context.l.tuningConnsNote(16),
          child: IntWheel(min: 1, max: 16, value: store.settings.connsPerNetwork, title: context.l.tuningConnsTypeTitle, onChanged: store.setConnsPerNetwork),
        ),
      ),
      const SizedBox(height: 10),
      Text(context.l.tuningConnsStart(4), style: txt(12, color: Rc.muted)),
    ]),
  );
}

/// How many downloads run at the same time, 1 to 10.
class AtOncePage extends StatelessWidget {
  const AtOncePage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: context.l.settingsDownloadsAtOnce,
    subtitle: context.l.tuningAtOnceSubtitle,
    child: ListView(padding: const EdgeInsets.all(16), children: [
      Text(context.l.tuningAtOnceBody, style: txt(13, color: Rc.soft)),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: store,
        builder: (context, _) => WheelCard(
          icon: 'hourglass',
          title: context.l.tuningAtOnceCardTitle,
          note: context.l.tuningAtOnceNote,
          child: IntWheel(min: 1, max: 10, value: store.settings.maxActive, title: context.l.settingsDownloadsAtOnce, onChanged: store.setMaxActive),
        ),
      ),
    ]),
  );
}
