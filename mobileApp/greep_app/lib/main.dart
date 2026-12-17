import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'commands.dart';
import 'feed_page.dart';
import 'hm10_link.dart';
import 'notifications.dart';
import 'scan_page.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

// import 'device_link.dart';

const bool useFakeDevice = true;
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // The control screen and the feed are both built for portrait.
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
  unawaited(Notifier.init());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Greep',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const ControlPage(),
      );
}

class ControlPage extends StatefulWidget {
  const ControlPage({super.key});

  @override
  State<ControlPage> createState() => _ControlPageState();
}

class _ControlPageState extends State<ControlPage> {
  final Hm10Link link = Hm10Link();
  // testing for fake device
  // final DeviceLink link = useFakeDevice ? FakeLink() : Hm10Link(); 
  bool busy = false;
  int tab = 0;

  // true = last command for that servo was "trek" (pulled)
  final Map<int, bool> pulled = {1: false, 2: false, 3: false};

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _connect() async {
    if (busy) return;
    final l = link;
    if (l is Hm10Link) {
      //real scan only for the real device
      final device = await Navigator.push<BluetoothDevice>(
        context,
        MaterialPageRoute(builder: (_) => const ScanPage()),
      );
      if (device == null) return;
      l.selectDevice(device);
    }
    setState(() => busy = true);
    try {
      await link.connect();
    } catch (e) {
      _toast('Verbinden mislukt: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _send(String command) async {
    try {
      await link.send('$command\n');
      if (useFakeDevice) _toast('Verstuurd: $command');
    } catch (e) {
      _toast('Versturen mislukt: $e');
    }
  }

  bool get _allPulled => pulled.values.every((p) => p);

  Future<void> _setAll(bool willPull) async {
    final cmd = willPull ? 'trek' : 'duw';

    // Alleen de vingers die nog niet in de gewenste stand staan.
    final toMove = [
      for (final k in pulled.keys)
        if (pulled[k] != willPull) k,
    ];

    setState(() {
      for (final k in toMove) {
        pulled[k] = willPull;
      }
    });

    if (toMove.length == pulled.length) {
      // Alle drie moeten bewegen: één commando zonder nummer, dan starten ze tegelijk.
      await _send(cmd);
    } else {
      // Gemengde stand: alleen de vingers die moeten bewegen, één voor één.
      for (final k in toMove) {
        await _send('$cmd $k');
        await Future.delayed(const Duration(milliseconds: 80));
      }
    }
  }

  /// Opens every finger, whatever state the app thinks they are in, so you can't hold the phone.
  Future<void> _forceOpen() async {
    setState(() {
      for (final k in pulled.keys) {
        pulled[k] = false;
      }
    });
    await _send('duw');
  }

  Future<void> _onTileToggle(FingerCommand c) async {
    final servo = c.servo;

    // Stop alles
    if (servo == null) {
      await _send(releaseCommand);
      return;
    }

    // Alle vingers
    if (servo == 0) {
      await _setAll(!_allPulled);
      return;
    }

    // Losse vinger
    final willPull = !(pulled[servo] ?? false);
    setState(() => pulled[servo] = willPull);
    await _send('${willPull ? 'trek' : 'duw'} $servo');
  }

  String? _sublabel(FingerCommand c) {
    final servo = c.servo;
    if (servo == null) return null;
    final isPulled = servo == 0 ? _allPulled : (pulled[servo] ?? false);
    return isPulled ? 'Duw' : 'Trek';
  }

  @override
  void dispose() {
    link.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final onFeed = tab == 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // White status bar icons over the black feed.
      value: onFeed ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        bottomNavigationBar: Theme(
          data: onFeed
              ? ThemeData(brightness: Brightness.dark, colorSchemeSeed: AppColors.teal)
              : Theme.of(context),
          child: NavigationBar(
            backgroundColor: onFeed ? Colors.black : null,
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.pan_tool), label: 'Hand'),
              NavigationDestination(icon: Icon(Icons.play_circle), label: 'Feed'),
            ],
          ),
        ),
        body: IndexedStack(
          index: tab,
          children: [
            _controls(text),
            FeedPage(
              visible: onFeed,
              onForceGrip: () {
                Notifier.show('Greep', tooMuchSocialMedia);
                if (link.connected.value) _forceOpen();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls(TextTheme text) => SafeArea(
        child: ValueListenableBuilder<bool>(
          valueListenable: link.connected,
          builder: (context, isConnected, _) {
            final tiles = [
              for (final c in fingerCommands)
                if (c.servo != null) c,
            ];
            final stop = fingerCommands.firstWhere((c) => c.servo == null);
            final rows = (tiles.length / 2).ceil();

            // No scrolling: the tiles take whatever height is left on the screen.
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(onScan: _connect),
                  const SizedBox(height: 12),
                  Text(
                    'Bedien je hand.',
                    style: text.displaySmall?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _StatusCard(
                    connected: isConnected,
                    onPressed: isConnected ? link.disconnect : _connect,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) => GridView.count(
                        crossAxisCount: 2,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio:
                            ((box.maxWidth - 16) / 2) / ((box.maxHeight - 16 * (rows - 1)) / rows),
                        children: [
                          for (final c in tiles)
                            _CommandTile(
                              icon: c.icon,
                              label: c.label,
                              sublabel: _sublabel(c),
                              enabled: isConnected,
                              onTap: () => _onTileToggle(c),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 56,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
                      onPressed: isConnected ? () => _onTileToggle(stop) : null,
                      icon: Icon(stop.icon),
                      label: Text(stop.label),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
}

// ---------- Small building blocks ----------

class _Header extends StatelessWidget {
  const _Header({required this.onScan});
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        ClipOval(
          child: Image.asset(
            'assets/icon/splash_logo.png',
            width: 32,
            height: 32,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.circle, color: AppColors.mint, size: 32),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Greep',
          style: text.titleLarge?.copyWith(
            color: AppColors.teal,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onScan,
          icon: const Icon(Icons.bluetooth_searching),
          color: AppColors.teal,
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.connected, required this.onPressed});
  final bool connected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.mint,
            child: Icon(Icons.bluetooth, color: AppColors.teal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Module',
                  style: text.titleMedium?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  connected ? 'Verbonden' : 'Niet verbonden',
                  style: text.bodyMedium?.copyWith(
                    color: connected ? AppColors.teal : AppColors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: onPressed,
            child: Text(connected ? 'Verbreek' : 'Verbind'),
          ),
        ],
      ),
    );
  }
}

class _CommandTile extends StatelessWidget {
  const _CommandTile({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.sublabel,
  });
  final IconData icon;
  final String label;
  final String? sublabel; // shows what the next tap does (Trek / Duw)
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(28);
    return Material(
      color: enabled ? AppColors.teal : AppColors.card,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 28, color: enabled ? AppColors.mint : AppColors.muted),
              // Shrinks the labels on short screens instead of overflowing the tile.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: text.titleMedium?.copyWith(
                          color: enabled ? Colors.white : AppColors.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (sublabel != null)
                        Text(
                          sublabel!,
                          style: text.bodyMedium?.copyWith(
                            color: enabled ? AppColors.mint : AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
