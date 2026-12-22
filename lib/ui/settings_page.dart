import 'package:flutter/material.dart';

import '../format.dart' as f;
import '../l10n/l10n.dart';
import '../model/store.dart';
import '../platform/native.dart';
import 'about_page.dart';
import 'computer_page.dart';
import 'language_page.dart';
import 'networks_page.dart';
import 'settings_tuning.dart';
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
      return PageFrame(
        title: context.l.commonSettings,
        child: ListView(
          padding: const EdgeInsets.only(top: 6, bottom: 40),
          children: [
            SettingGroup(
              heading: context.l.settingsGroupDownloads,
              children: [
                SettingRow(
                  icon: 'folder',
                  title: context.l.settingsDownloadFolder,
                  value: _folderLabel(context, store.downloadsDir),
                  onTap: () => go(context, _FolderPage(store: store)),
                ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'speed',
                    title: context.l.settingsSpeedLimit,
                    value: switch (st.limitMode) {
                      'each' => context.l.settingsLimitEach(f.speed(st.limitValue)),
                      'all' => context.l.settingsLimitAll(f.speed(st.limitValue)),
                      _ => context.l.commonNoLimit,
                    },
                    onTap: () => go(context, LimitsPage(store: store)),
                  ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'connections',
                    title: context.l.settingsConnections,
                    value: context.l.settingsConnsValue(st.connsPerNetwork),
                    onTap: () => go(context, ConnectionsPage(store: store)),
                  ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'hourglass',
                    title: context.l.settingsDownloadsAtOnce,
                    value: context.l.settingsAtOnceValue(st.maxActive),
                    onTap: () => go(context, AtOncePage(store: store)),
                  ),
                if (store.hasEngine)
                  SettingRow(
                    icon: 'wifi',
                    title: context.l.settingsNetworks,
                    value: store.mobileDataOn ? context.l.settingsNetworksBoth : context.l.commonWifi,
                    onTap: () => go(context, NetworksPage(store: store)),
                  ),
              ],
            ),
            SettingGroup(
              heading: context.l.settingsGroupApp,
              children: [
                SettingRow(
                  icon: 'inbox',
                  title: context.l.settingsNotifications,
                  value: st.notifyDone ? context.l.settingsNotifyAll : context.l.settingsNotifyProgressOnly,
                  onTap: () => go(context, _NotifyPage(store: store)),
                ),
                SettingRow(
                  icon: 'theme',
                  title: context.l.settingsTheme,
                  value: st.theme == 'light' ? context.l.settingsThemeLight : context.l.settingsThemeBlack,
                  onTap: () => go(context, _ThemePage(store: store)),
                ),
                SettingRow(
                  icon: 'globe',
                  title: context.l.settingsLanguage,
                  value: _languageLabel(context, st.language),
                  onTap: () => go(context, LanguagePage(store: store)),
                ),
                // Just ask (the orb at the top) understands English only, typed or spoken.
                SettingRow(icon: 'help', title: context.l.settingsJustAsk, value: context.l.settingsJustAskValue),
                SettingRow(
                  icon: 'curves',
                  title: context.l.settingsSpeedHistory,
                  value: context.l.settingsSpeedHistoryValue,
                  trailing: TextButton(
                    onPressed: store.speedLog.traces.isEmpty ? null : () => _clearHistory(context),
                    child: Text(context.l.commonClear, style: txt(13.5, color: store.speedLog.traces.isEmpty ? Rc.faint : Rc.n2)),
                  ),
                ),
                SettingRow(
                  icon: 'paste',
                  title: context.l.settingsCopiedLinks,
                  value: context.l.settingsCopiedLinksValue,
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
              heading: context.l.settingsGroupTools,
              children: [
                SettingRow(
                  icon: 'peak',
                  title: context.l.settingsSpeedTest,
                  value: context.l.settingsSpeedTestValue,
                  onTap: () => go(context, SpeedTestPage(store: store)),
                ),
                if (computerLinkReady)
                  SettingRow(
                    icon: 'screens',
                    title: context.l.settingsYourComputer,
                    value: context.l.settingsYourComputerValue,
                    onTap: () => go(context, ComputerPage(store: store)),
                  ),
              ],
            ),
            if (store.videoSites) SettingGroup(heading: context.l.settingsGroupVideoSites, children: [_VideoUpdateRow()]),
            SettingGroup(
              children: [
                SettingRow(
                  icon: 'help',
                  title: context.l.settingsAbout,
                  value: context.l.settingsAboutValue,
                  onTap: () => go(context, AboutPage(store: store)),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  Future<void> _clearHistory(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Rc.raised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Rc.lineStrong)),
        title: Text(c.l.settingsClearHistoryTitle, style: txt(16, weight: FontWeight.w600)),
        content: Text(c.l.settingsClearHistoryBody, style: txt(13, color: Rc.soft)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.commonCancel, style: txt(14, color: Rc.soft))),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(c.l.commonClear, style: txt(14, color: Rc.red))),
        ],
      ),
    );
    if (yes == true) await store.clearSpeedHistory();
  }

  static String _folderLabel(BuildContext context, String path) =>
      path.isEmpty ? context.l.settingsThisPhone : path.replaceFirst('/storage/emulated/0/', '');

  /// The chosen language in its own name, or "Same as the phone" when it follows the phone.
  static String _languageLabel(BuildContext context, String code) {
    for (final (id, name) in languages) {
      if (id == code) return name;
    }
    return context.l.settingsLanguageSystem;
  }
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
    title: _busy ? context.l.settingsVideoUpdating : context.l.settingsVideoUpdate,
    value: _note ?? context.l.settingsVideoUpdateValue,
    onTap: _busy
        ? null
        : () async {
            final l = context.l;
            setState(() => _busy = true);
            try {
              final r = await NativeJobs.updateVideoSupport();
              setState(() => _note = r.isEmpty ? l.settingsVideoUpToDate : r);
            } catch (e) {
              setState(() => _note = l.settingsVideoUpdateFailed('$e'));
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
    title: context.l.settingsDownloadFolder,
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l.settingsFolderSavedIn, style: txt(12, color: Rc.soft)),
              const SizedBox(height: 4),
              SelectableText(store.downloadsDir, style: fig(13, color: Rc.n2)),
              const SizedBox(height: 12),
              Text(
                store.downloadsDir.contains('/Download/')
                    ? context.l.settingsFolderPublicNote
                    : context.l.settingsFolderPrivateNote,
                style: txt(12.5, color: Rc.soft),
              ),
            ],
          ),
        ),
      ],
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
      title: context.l.settingsNotifications,
      child: ListView(
        padding: const EdgeInsets.only(top: 6),
        children: [
          SettingGroup(
            children: [
              SettingRow(
                icon: 'download',
                title: context.l.settingsNotifyProgress,
                value: context.l.settingsNotifyProgressValue,
              ),
              SettingRow(
                icon: 'done',
                title: context.l.settingsNotifyDone,
                trailing: Switch(
                  value: store.settings.notifyDone,
                  onChanged: (v) {
                    store.settings.notifyDone = v;
                    store.changed();
                    Native.setNotifyDone(v);
                  },
                ),
              ),
              SettingRow(icon: 'control', title: context.l.settingsNotifyPhoneSettings, onTap: Native.notificationSettings),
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
      title: context.l.settingsTheme,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              option('black', context.l.settingsThemeBlack, Colors.black, const Color(0xFF08080A), Colors.white),
              const SizedBox(width: 12),
              option('light', context.l.settingsThemeLight, const Color(0xFFF5F5F7), Colors.white, Colors.black),
            ],
          ),
        ],
      ),
    );
  }
}
