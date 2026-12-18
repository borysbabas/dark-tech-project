import 'dart:async';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'app_theme.dart';
import 'feed_posts.dart';

/// Every this many swipes the feed opens the hand, without asking, so you drop the phone.
const forceOpenAfterScrolls = 10;

const _red = Color(0xFFFE2C55); // likes and follow
const _cokeRed = Color(0xFFE41E2B);
const _verified = Color(0xFF20D5EC);
const _saved = Color(0xFFFACE15);
const _shadow = [Shadow(blurRadius: 6, color: Colors.black54)];

/// Every 4th video is an ad.
Post _postAt(int i) =>
    i % 4 == 3 ? adPosts[(i ~/ 4) % adPosts.length] : catPosts[(i - i ~/ 4) % catPosts.length];

/// 9.310 -> "9310", 12.400 -> "12,4K", 1.204.000 -> "1,2M"
String _count(int n) {
  if (n < 10000) return '$n';
  final (value, unit) = n >= 1000000 ? (n / 1000000, 'M') : (n / 1000, 'K');
  return '${value.toStringAsFixed(1).replaceAll('.0', '').replaceAll('.', ',')}$unit';
}

Color _avatarColor(String name) =>
    Colors.primaries[name.codeUnits.fold(0, (a, b) => a + b) % Colors.primaries.length];

class FeedPage extends StatefulWidget {
  const FeedPage({super.key, required this.onForceOpen, this.visible = true});

  /// Opens the hand. Returns false when it can't, because no module is connected.
  final bool Function() onForceOpen;

  /// False while another tab is open, so nothing plays in the background.
  final bool visible;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int scrolls = 0;
  int current = 0;
  String? warning;
  Timer? warningTimer;

  void _onPageChanged(int page) {
    setState(() => current = page);
    scrolls++;
    if (scrolls % forceOpenAfterScrolls == 0) _forceOpen();
  }

  void _forceOpen() {
    final opening = widget.onForceOpen();
    HapticFeedback.heavyImpact();
    setState(() => warning = opening
        ? 'Greep opent nu je hand.'
        : 'Je hand gaat niet open, want de module is niet verbonden.');
    warningTimer?.cancel();
    warningTimer = Timer(const Duration(seconds: 4), () => setState(() => warning = null));
  }

  @override
  void dispose() {
    warningTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              scrollDirection: Axis.vertical,
              allowImplicitScrolling: true, // buffers the next video before you get there
              onPageChanged: _onPageChanged,
              itemBuilder: (context, i) =>
                  _PostView(post: _postAt(i), active: widget.visible && i == current),
            ),
            const _TopBar(),
            IgnorePointer(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => SlideTransition(
                  position: Tween(begin: const Offset(0, -1), end: Offset.zero).animate(animation),
                  child: child,
                ),
                child: warning == null ? const SizedBox() : _OpenWarning(message: warning!),
              ),
            ),
          ],
        ),
      );
}

/// Drops in from the top like a phone notification.
class _OpenWarning extends StatelessWidget {
  const _OpenWarning({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => SafeArea(
        bottom: false,
        child: Semantics(
          liveRegion: true,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [BoxShadow(blurRadius: 24, color: Colors.black45)],
            ),
            child: Row(
              children: [
                const Icon(Icons.pan_tool, color: Colors.white, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Genoeg gescrold',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(message, style: const TextStyle(color: Colors.white, fontSize: 15)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  Widget _tab(String label, bool selected) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white60,
              fontSize: 17,
              fontWeight: FontWeight.w700,
              shadows: _shadow,
            ),
          ),
          const SizedBox(height: 5),
          Container(
            width: 28,
            height: 3,
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Icon(Icons.live_tv, color: Colors.white, size: 26, shadows: _shadow),
                const Spacer(),
                _tab('Volgend', false),
                const SizedBox(width: 20),
                _tab('Voor jou', true),
                const Spacer(),
                const Icon(Icons.search, color: Colors.white, size: 28, shadows: _shadow),
              ],
            ),
          ),
        ),
      );
}

class _PostView extends StatefulWidget {
  const _PostView({required this.post, required this.active});
  final Post post;
  final bool active;

  @override
  State<_PostView> createState() => _PostViewState();
}

class _PostViewState extends State<_PostView> with SingleTickerProviderStateMixin {
  late final video = VideoPlayerController.networkUrl(Uri.parse(widget.post.video))
    ..setLooping(true);
  late final disc = AnimationController(vsync: this, duration: const Duration(seconds: 5));
  final hearts = <(Key, Offset, double)>[];
  bool paused = false, failed = false, ctaLit = false;
  Timer? ctaTimer;

  Post get post => widget.post;

  @override
  void initState() {
    super.initState();
    video.initialize().then(
          (_) => mounted ? setState(() {}) : null,
          onError: (_) => mounted ? setState(() => failed = true) : null,
        );
    _sync();
  }

  @override
  void didUpdateWidget(_PostView old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) {
      paused = false;
      _sync();
    }
  }

  void _sync() {
    final playing = widget.active && !paused;
    playing ? video.play() : video.pause();
    playing ? disc.repeat() : disc.stop();
    // Like real ads: the button turns brand red after a moment of watching.
    ctaTimer?.cancel();
    if (post.isAd && playing && !ctaLit) {
      ctaTimer = Timer(const Duration(seconds: 2), () => setState(() => ctaLit = true));
    }
  }

  void _likeAt(TapDownDetails d) {
    HapticFeedback.lightImpact();
    setState(() {
      post.liked = true;
      hearts.add((UniqueKey(), d.localPosition, (Random().nextDouble() - 0.5) * 0.6));
    });
  }

  @override
  void dispose() {
    ctaTimer?.cancel();
    disc.dispose();
    video.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final v = video.value;
    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() {
            paused = !paused;
            _sync();
          }),
          onDoubleTapDown: _likeAt,
          child: v.isInitialized
              ? FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox.fromSize(size: v.size, child: VideoPlayer(video)),
                )
              : failed
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off, color: Colors.white54, size: 40),
                        SizedBox(height: 8),
                        Text('Video kan niet worden geladen', style: TextStyle(color: Colors.white54)),
                      ],
                    )
                  : const SizedBox(),
        ),
        // Keeps the white text readable on bright videos.
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
              ),
            ),
          ),
        ),
        if (post.adCopy != null)
          IgnorePointer(
            child: Align(
              alignment: const Alignment(0, -0.45),
              child: Text(
                post.adCopy!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  letterSpacing: -1,
                  shadows: _shadow,
                ),
              ),
            ),
          ),
        if (paused)
          const IgnorePointer(
            child: Center(child: Icon(Icons.play_arrow_rounded, size: 96, color: Colors.white54)),
          ),
        for (final (key, at, tilt) in hearts)
          Positioned(
            key: key,
            left: at.dx - 50,
            top: at.dy - 50,
            child: _BurstHeart(
              tilt: tilt,
              onDone: () => setState(() => hearts.removeWhere((h) => h.$1 == key)),
            ),
          ),
        Positioned(right: 8, bottom: 20, child: _rail(context)),
        Positioned(left: 12, right: 88, bottom: 20, child: _info(context)),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: VideoProgressIndicator(
            video,
            allowScrubbing: true,
            padding: EdgeInsets.zero,
            colors: const VideoProgressColors(
              playedColor: Colors.white,
              bufferedColor: Colors.white24,
              backgroundColor: Colors.white10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _rail(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 52,
            height: 62,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                _Avatar(post: post, size: 50),
                if (!post.following)
                  Positioned(
                    bottom: 0,
                    child: GestureDetector(
                      onTap: () => setState(() => post.following = true),
                      child: const CircleAvatar(
                        radius: 11,
                        backgroundColor: _red,
                        child: Icon(Icons.add, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _RailButton(
            icon: Icons.favorite,
            color: post.liked ? _red : Colors.white,
            label: _count(post.likes + (post.liked ? 1 : 0)),
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => post.liked = !post.liked);
            },
          ),
          _RailButton(
            icon: Icons.textsms,
            label: _count(post.commentCount),
            onTap: () => _showComments(context, post, () => setState(() {})),
          ),
          _RailButton(
            icon: Icons.bookmark,
            color: post.saved ? _saved : Colors.white,
            label: _count(post.saves + (post.saved ? 1 : 0)),
            onTap: () => setState(() => post.saved = !post.saved),
          ),
          _RailButton(
            icon: Icons.reply,
            flip: true,
            label: _count(post.shares + post.shared),
            onTap: () => _showShare(context, post, () => setState(() => post.shared++)),
          ),
          const SizedBox(height: 4),
          RotationTransition(
            turns: disc,
            child: Container(
              width: 46,
              height: 46,
              padding: const EdgeInsets.all(9),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [Color(0xFF444444), Color(0xFF111111)]),
              ),
              child: _Avatar(post: post, size: 28),
            ),
          ),
        ],
      );

  Widget _info(BuildContext context) {
    const white = TextStyle(color: Colors.white, fontSize: 15, shadows: _shadow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                post.user,
                overflow: TextOverflow.ellipsis,
                style: white.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            if (post.isAd) ...[
              const SizedBox(width: 4),
              const Icon(Icons.verified, size: 16, color: _verified),
            ],
          ],
        ),
        if (post.isAd)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text('Gesponsord', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              for (final word in post.caption.split(' '))
                TextSpan(
                  text: '$word ',
                  style: word.startsWith('#') ? const TextStyle(fontWeight: FontWeight.w700) : null,
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: white,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.music_note, size: 15, color: Colors.white, shadows: _shadow),
            const SizedBox(width: 4),
            Expanded(
              child: Text(post.sound, maxLines: 1, overflow: TextOverflow.ellipsis, style: white),
            ),
          ],
        ),
        if (post.isAd) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _showProduct(context),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: ctaLit ? _cokeRed : Colors.white24,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Text(post.cta!, style: white.copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.post, required this.size});
  final Post post;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: post.isAd ? _cokeRed : _avatarColor(post.user),
          border: Border.all(color: Colors.white, width: size / 30),
        ),
        child: Text(
          post.isAd ? 'Coca\nCola' : post.user[0].toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontStyle: post.isAd ? FontStyle.italic : null,
            fontSize: post.isAd ? size / 4.5 : size / 2.4,
            height: 1,
          ),
        ),
      );
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = Colors.white,
    this.flip = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool flip;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              Transform.flip(
                flipX: flip,
                child: Icon(icon, size: 36, color: color, shadows: _shadow),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  shadows: _shadow,
                ),
              ),
            ],
          ),
        ),
      );
}

/// The heart that pops up where you double-tap.
class _BurstHeart extends StatelessWidget {
  const _BurstHeart({required this.tilt, required this.onDone});
  final double tilt;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          onEnd: onDone,
          builder: (_, t, child) => Opacity(
            opacity: t < 0.6 ? 1 : (1 - t) / 0.4,
            child: Transform.rotate(
              angle: tilt,
              child: Transform.scale(scale: t < 0.2 ? 0.6 + t * 3 : 1.2 + (t - 0.2) * 0.4, child: child),
            ),
          ),
          child: const Icon(Icons.favorite, size: 100, color: _red, shadows: _shadow),
        ),
      );
}

const _sheetShape = RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16)));

void _showComments(BuildContext context, Post post, VoidCallback onChanged) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: _sheetShape,
      builder: (_) => _CommentSheet(post: post, onChanged: onChanged),
    );

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.post, required this.onChanged});
  final Post post;
  final VoidCallback onChanged;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  final input = TextEditingController();
  final liked = <Comment>{};

  void _send() {
    final text = input.text.trim();
    if (text.isEmpty) return;
    setState(() {
      widget.post.comments.insert(0, (user: 'jij', text: text, likes: 0, age: 'nu'));
      widget.post.commentCount++;
    });
    widget.onChanged();
    input.clear();
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    const grey = TextStyle(color: Colors.black45, fontSize: 12);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '${_count(post.commentCount)} reacties',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: post.comments.length,
                itemBuilder: (context, i) {
                  final c = post.comments[i];
                  final isLiked = liked.contains(c);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: _avatarColor(c.user),
                          child: Text(c.user[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.user, style: grey.copyWith(fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(c.text, style: const TextStyle(fontSize: 15, color: Colors.black87)),
                              const SizedBox(height: 4),
                              Text('${c.age}     Antwoorden', style: grey),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => isLiked ? liked.remove(c) : liked.add(c)),
                          child: Column(
                            children: [
                              Icon(
                                isLiked ? Icons.favorite : Icons.favorite_border,
                                size: 18,
                                color: isLiked ? _red : Colors.black38,
                              ),
                              Text(_count(c.likes + (isLiked ? 1 : 0)), style: grey),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: input,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Voeg een reactie toe...',
                          isDense: true,
                          filled: true,
                          fillColor: const Color(0xFFF1F1F2),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_upward_rounded),
                      color: _red,
                      onPressed: _send,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showShare(BuildContext context, Post post, VoidCallback onShared) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: _sheetShape,
      builder: (sheet) {
        void share(String message) {
          Navigator.pop(sheet);
          onShared();
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }

        Widget target(String label, Color color, Widget icon, String message, [VoidCallback? also]) =>
            GestureDetector(
              onTap: () {
                also?.call();
                share(message);
              },
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    CircleAvatar(radius: 26, backgroundColor: color, child: icon),
                    const SizedBox(height: 6),
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            );

        Widget row(List<Widget> children) =>
            SizedBox(height: 84, child: ListView(scrollDirection: Axis.horizontal, children: children));

        const white = Colors.white;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Delen naar', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 16),
                row([
                  for (final name in ['Sanne', 'Daan', 'Lotte', 'Milan', 'Noor', 'Fleur'])
                    target(name, _avatarColor(name), Text(name[0], style: const TextStyle(color: white)),
                        'Verstuurd naar $name'),
                ]),
                const Divider(),
                row([
                  target('Link kopiëren', const Color(0xFF2B7FFF), const Icon(Icons.link, color: white),
                      'Link gekopieerd', () => Clipboard.setData(ClipboardData(text: post.video))),
                  target('WhatsApp', const Color(0xFF25D366), const Icon(Icons.chat, color: white),
                      'Gedeeld via WhatsApp'),
                  target('Instagram', const Color(0xFFE1306C), const Icon(Icons.camera_alt_outlined, color: white),
                      'Gedeeld via Instagram'),
                  target('Berichten', const Color(0xFF34C759), const Icon(Icons.sms, color: white),
                      'Gedeeld via Berichten'),
                  target('E-mail', const Color(0xFF1E88E5), const Icon(Icons.mail, color: white),
                      'Gedeeld via e-mail'),
                ]),
              ],
            ),
          ),
        );
      },
    );

/// Where the ad button leads: a one-tap shop, as real in-feed ads do.
void _showProduct(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: _sheetShape,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(color: _cokeRed, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_drink, color: Colors.white, size: 40),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Coca-Cola Original Taste', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text('6 x 330 ml · ijskoud bezorgd', style: TextStyle(color: Colors.black54)),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Text('€ 5,49', style: TextStyle(color: _cokeRed, fontWeight: FontWeight.w800, fontSize: 18)),
                            SizedBox(width: 8),
                            Text(
                              '€ 8,24',
                              style: TextStyle(color: Colors.black38, decoration: TextDecoration.lineThrough),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.bolt, color: Colors.amber, size: 18),
                  SizedBox(width: 6),
                  Text('Binnen 20 minuten bezorgd · 2 + 1 gratis'),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _cokeRed),
                  onPressed: () {
                    Navigator.pop(sheet);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Toegevoegd aan je winkelwagen 🛒')));
                  },
                  child: const Text('In winkelwagen'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
