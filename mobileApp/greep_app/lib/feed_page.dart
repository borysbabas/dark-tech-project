import 'package:material_ui/material_ui.dart';
import 'app_theme.dart';

/// Every this many swipes the feed closes the hand, without asking.
const forceGripAfterScrolls = 10;

const _adSlogans = [
  'Grijp er een.',
  'Je hand wil een Coca-Cola.',
  'Dorst? Pak een flesje.',
];

class FeedPage extends StatefulWidget {
  const FeedPage({super.key, required this.onForceGrip});
  final VoidCallback onForceGrip;

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int scrolls = 0;

  void _onPageChanged(int _) {
    scrolls++;
    if (scrolls % forceGripAfterScrolls == 0) widget.onForceGrip();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: PageView.builder(
          scrollDirection: Axis.vertical,
          allowImplicitScrolling: true, // loads the next cat before you get there
          onPageChanged: _onPageChanged,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: i % 4 == 3
                  ? _CokeAd(slogan: _adSlogans[(i ~/ 4) % _adSlogans.length])
                  : _CatVideo(index: i),
            ),
          ),
        ),
      );
}

class _CatVideo extends StatelessWidget {
  const _CatVideo({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: AppColors.dark,
        child: Image.network(
          // The query only defeats the image cache, so every card gets another cat.
          'https://cataas.com/cat/gif?i=$index',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          loadingBuilder: (_, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator(color: AppColors.mint)),
          errorBuilder: (_, _, _) =>
              const Center(child: Icon(Icons.pets, size: 64, color: AppColors.mint)),
        ),
      );
}

class _CokeAd extends StatelessWidget {
  const _CokeAd({required this.slogan});
  final String slogan;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: const Color(0xFFE41E2B),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gesponsord',
              style: text.bodyMedium?.copyWith(
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(Icons.local_drink, size: 96, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              'Coca-Cola',
              style: text.displaySmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
            Text(
              slogan,
              style: text.titleLarge?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
