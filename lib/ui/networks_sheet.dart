import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> openNetworks(BuildContext context, Store store) => showSheet(context, (_) => _Networks(store: store));

/// Every network at once: Wi-Fi and mobile data together on one download.
class _Networks extends StatelessWidget {
  const _Networks({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final nets = store.networks;
          final total = nets.fold<int>(0, (s, n) => s + (n.enabled ? n.speed : 0));
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              SheetHead(
                title: 'Networks',
                subtitle: 'Each download uses every network you leave on',
                trailing: Text(f.speed(total), style: fig(13, color: Rc.n2)),
              ),
              const SizedBox(height: 14),
              Panel(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  for (final n in nets)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                      child: Row(children: [
                        Glyph(n.kind == 'phone' ? 'phone' : (n.kind == 'ethernet' ? 'ethernet' : 'wifi'), size: 18),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(n.id == 'system' ? 'This phone\'s connection' : n.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 4),
                            SizedBox(width: 140, child: FlowBar(value: total == 0 ? 0 : n.speed / total, live: n.speed > 0, height: 2, colors: [Rc.network(n.kind), Rc.n3])),
                          ]),
                        ),
                        Text(f.speed(n.speed), style: fig(12, color: n.enabled ? Rc.text : Rc.muted)),
                        const SizedBox(width: 6),
                        if (n.id != 'system')
                          Tooltip(
                            message: n.enabled ? 'Stop using ${n.name}' : 'Use ${n.name}',
                            child: Switch(value: n.enabled, onChanged: (v) => store.setNetwork(n, v)),
                          ),
                      ]),
                    ),
                ]),
              ),
              const SizedBox(height: 12),
              Panel(
                padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                child: Row(children: [
                  const Glyph('phone', size: 18),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Mobile data with Wi-Fi', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(
                        store.mobileDataAvailable
                            ? 'Keeps mobile data on next to Wi-Fi so both carry your downloads. Uses your data plan.'
                            : 'This phone has no mobile data right now.',
                        style: const TextStyle(fontSize: 11.5, color: Rc.soft),
                      ),
                    ]),
                  ),
                  Tooltip(
                    message: store.mobileDataOn ? 'Stop using mobile data' : 'Use mobile data too',
                    child: Switch(value: store.mobileDataOn, onChanged: store.mobileDataAvailable ? store.setMobileData : null),
                  ),
                ]),
              ),
            ]),
          );
        },
      );
}
