import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../model/store.dart';
import '../platform/native.dart';
import 'computer_page.dart';
import 'job_menu.dart' show limitSteps;
import 'networks_page.dart';
import 'speedtest_page.dart';
import 'theme.dart';
import 'widgets.dart';

/// Settings: one list, each setting opens its own page.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final st = store.settings;
      String limit(int v) => v == 0 ? 'No limit' : f.speed(v);
      return PageFrame(
        title: 'Settings',
        child: ListView(
          padding: const EdgeInsets.only(top: 6, bottom: 40),
          children: [
            SettingGroup(
              heading: 'Downloads',
              children: [
                SettingRow(
                  icon: 'folder',
                  title: 'Download folder',
                  value: _folderLabel(store.downloadsDir),
                  onTap: () => go(context, _FolderPage(store: store)),
                ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'speed',
                    title: 'Speed limits',
                    value: 'Each new download: ${limit(st.defaultLimit)}  ·  All: ${limit(st.overallDown)}',
                    onTap: () => go(context, _LimitsPage(store: store)),
                  ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'connections',
                    title: 'Connections',
                    value: st.connections == 0 ? 'Automatic' : '${st.connections} per download',
                    onTap: () => go(context, _ConnectionsPage(store: store)),
                  ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'wifi',
                    title: 'Networks',
                    value: store.mobileDataOn ? 'Wi-Fi and mobile data together' : 'Wi-Fi',
                    onTap: () => go(context, NetworksPage(store: store)),
                  ),
              ],
            ),
            SettingGroup(
              heading: 'App',
              children: [
                SettingRow(
                  icon: 'inbox',
                  title: 'Notifications',
                  value: st.notifyDone ? 'Progress and when downloads finish' : 'Progress only',
                  onTap: () => go(context, _NotifyPage(store: store)),
                ),
                SettingRow(
                  icon: 'theme',
                  title: 'Theme',
                  value: st.theme == 'light' ? 'Light' : 'Black',
                  onTap: () => go(context, _ThemePage(store: store)),
                ),
                SettingRow(
                  icon: 'paste',
                  title: 'Copied links',
                  value: 'Open Add with a link you copied',
                  trailing: Switch(
                    value: st.useClipboard,
                    onChanged: (v) {
                      st.useClipboard = v;
                      store.changed();
                    },
                  ),
                ),
              ],
            ),
            SettingGroup(
              heading: 'Tools',
              children: [
                SettingRow(
                  icon: 'dashboard',
                  title: 'Speed test',
                  value: 'Wi-Fi, mobile data and all together',
                  onTap: () => go(context, SpeedTestPage(store: store)),
                ),
                SettingRow(
                  icon: 'screens',
                  title: 'Your computer',
                  value: 'Send links to Rustium on your computer',
                  onTap: () => go(context, ComputerPage(store: store)),
                ),
              ],
            ),
            if (store.videoSites) SettingGroup(heading: 'Video sites', children: [_VideoUpdateRow()]),
            SettingGroup(
              children: [
                SettingRow(
                  icon: 'help',
                  title: 'About',
                  value: 'Version, licence, privacy',
                  onTap: () => go(context, _AboutPage(store: store)),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  static String _folderLabel(String path) => path.isEmpty ? 'This phone' : path.replaceFirst('/storage/emulated/0/', '');
}

class _VideoUpdateRow extends StatefulWidget {
  @override
  State<_VideoUpdateRow> createState() => _VideoUpdateRowState();
}

class _VideoUpdateRowState extends State<_VideoUpdateRow> {
  String? _note;
  bool _busy = false;

  @override
  Widget build(BuildContext context) => SettingRow(
    icon: 'retry',
    title: _busy ? 'Updating video support' : 'Update video support',
    value: _note ?? 'Sites change often. Update when one stops working.',
    onTap: _busy
        ? null
        : () async {
            setState(() => _busy = true);
            try {
              final r = await NativeJobs.updateVideoSupport();
              setState(() => _note = r.isEmpty ? 'Up to date' : r);
            } catch (e) {
              setState(() => _note = 'Could not update: $e');
            } finally {
              if (mounted) setState(() => _busy = false);
            }
          },
  );
}

class _FolderPage extends StatelessWidget {
  const _FolderPage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Download folder',
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Files are saved in', style: txt(12, color: Rc.soft)),
              const SizedBox(height: 4),
              SelectableText(store.downloadsDir, style: fig(13, color: Rc.n2)),
              const SizedBox(height: 12),
              Text(
                store.downloadsDir.contains('/Download/')
                    ? 'You find them in the Files app under Downloads, Rustium. Photos and videos also show in your gallery.'
                    : 'This phone keeps them in the app\'s own folder. Use Share on a finished download to move one elsewhere.',
                style: txt(12.5, color: Rc.soft),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LimitsPage extends StatelessWidget {
  const _LimitsPage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final st = store.settings;
      String label(int v) => v == 0 ? 'No limit' : f.speed(v);
      Widget block(String icon, String title, String sub, int value, ValueChanged<int> pick) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Glyph(icon, size: 16),
                const SizedBox(width: 8),
                Text(title, style: txt(14, weight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 3),
            Text(sub, style: txt(12, color: Rc.soft)),
            const SizedBox(height: 10),
            Choices<int>(values: limitSteps, selected: value, label: label, onPick: pick),
          ],
        ),
      );
      return PageFrame(
        title: 'Speed limits',
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            block('added', 'Each new download', 'Where every download starts. Change one on its own screen.', st.defaultLimit, (v) {
              st.defaultLimit = v;
              store.changed();
            }),
            block(
              'download',
              'All downloads together',
              'Leaves room for video calls and the rest of the phone.',
              st.overallDown,
              (v) => store.setOverallLimits(down: v),
            ),
            block(
              'upload',
              'Upload for torrents',
              'How much the phone shares back while torrents download.',
              st.overallUp,
              (v) => store.setOverallLimits(up: v),
            ),
          ],
        ),
      );
    },
  );
}

class _ConnectionsPage extends StatelessWidget {
  const _ConnectionsPage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => PageFrame(
      title: 'Connections',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'A web download is cut into pieces fetched over several connections at once, on every network you use. More connections can be faster; some servers allow only a few.',
            style: txt(13, color: Rc.soft),
          ),
          const SizedBox(height: 16),
          Choices<int>(
            values: const [0, 2, 4, 6, 8],
            selected: store.settings.connections,
            label: (v) => v == 0 ? 'Automatic' : '$v',
            onPick: (v) {
              store.settings.connections = v;
              store.changed();
            },
          ),
          const SizedBox(height: 12),
          Text('Automatic opens 4 on each network. This applies to new downloads.', style: txt(12, color: Rc.muted)),
        ],
      ),
    ),
  );
}

class _NotifyPage extends StatelessWidget {
  const _NotifyPage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => PageFrame(
      title: 'Notifications',
      child: ListView(
        padding: const EdgeInsets.only(top: 6),
        children: [
          SettingGroup(
            children: [
              SettingRow(
                icon: 'download',
                title: 'Progress',
                value: 'Always shown while downloading, so the phone keeps downloads going with the app closed',
              ),
              SettingRow(
                icon: 'done',
                title: 'When downloads finish',
                trailing: Switch(
                  value: store.settings.notifyDone,
                  onChanged: (v) {
                    store.settings.notifyDone = v;
                    store.changed();
                    Native.setNotifyDone(v);
                  },
                ),
              ),
              SettingRow(icon: 'control', title: 'Phone notification settings', onTap: Native.notificationSettings),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ThemePage extends StatelessWidget {
  const _ThemePage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    Widget option(String id, String label, Color page, Color card, Color text) {
      final on = store.settings.theme == id;
      return Expanded(
        child: GestureDetector(
          onTap: () {
            store.settings.theme = id;
            store.changed();
            Rc.apply(light: id == 'light');
            store.themeVersion.value++;
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Rc.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: on ? Rc.n2 : Rc.line, width: on ? 1.5 : 1),
            ),
            child: Column(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(color: page, borderRadius: BorderRadius.circular(9)),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 8,
                        width: 60,
                        decoration: BoxDecoration(color: text.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(3)),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: card,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: text.withValues(alpha: 0.1)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 3,
                        decoration: BoxDecoration(gradient: Rc.rampGradient(), borderRadius: BorderRadius.circular(2)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(label, style: txt(13.5, weight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );
    }

    return PageFrame(
      title: 'Theme',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              option('black', 'Black', Colors.black, const Color(0xFF08080A), Colors.white),
              const SizedBox(width: 12),
              option('light', 'Light', const Color(0xFFF5F5F7), Colors.white, Colors.black),
            ],
          ),
        ],
      ),
    );
  }
}

class _AboutPage extends StatelessWidget {
  const _AboutPage({required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'About',
    child: FutureBuilder<String>(
      future: Native.version(),
      builder: (context, v) => ListView(
        padding: const EdgeInsets.only(top: 6, bottom: 30),
        children: [
          SettingGroup(
            children: [
              SettingRow(icon: 'info', title: 'Version', value: v.data ?? ''),
              SettingRow(
                icon: 'chip',
                title: 'Edition',
                value: switch (store.edition) {
                  'full' => 'Full: web, torrents and video sites',
                  'play' => 'Google Play: web and torrents',
                  _ => 'iPhone: web downloads, your computer, AirPlay',
                },
              ),
              SettingRow(icon: 'code', title: 'Free and open source', value: 'Apache-2.0. Built in Rust.'),
              SettingRow(icon: 'saved', title: 'Private', value: 'Nothing about you is collected or sent anywhere.'),
              SettingRow(icon: 'globe', title: 'Peer countries', value: 'IP to Country Lite by DB-IP (db-ip.com), CC BY 4.0'),
              SettingRow(
                icon: 'documents',
                title: 'Open source licences',
                onTap: () => showLicensePage(context: context, applicationName: 'Rustium Downloader', applicationVersion: v.data),
              ),
            ],
          ),
          Center(
            child: Text('rustium.app', style: fig(12, color: Rc.soft)),
          ),
        ],
      ),
    ),
  );
}
