// Feed content. Videos are free Mixkit stock clips (no attribution needed), streamed like a real feed.

typedef Comment = ({String user, String text, int likes, String age});

class Post {
  Post({
    required int mixkitId,
    required this.user,
    required this.caption,
    required this.sound,
    required this.likes,
    required this.commentCount,
    required this.shares,
    required this.saves,
    required Iterable<Comment> comments,
    this.cta,
    this.adCopy,
  })  : video = 'https://assets.mixkit.co/videos/$mixkitId/$mixkitId-720.mp4',
        comments = comments.toList();

  final String video, user, caption, sound;
  final int likes, shares, saves;
  int commentCount;
  final List<Comment> comments;

  /// Set on ads only: the button text and the line printed over the video.
  final String? cta, adCopy;
  bool get isAd => cta != null;

  bool liked = false, saved = false, following = false;
  int shared = 0;
}

const _catComments = <Comment>[
  (user: 'jesse', text: 'hij kijkt alsof ik hem iets schuldig ben 😭', likes: 4120, age: '3u'),
  (user: 'emma.k', text: 'mijn kat doet precies hetzelfde om 3 uur s nachts', likes: 2381, age: '1d'),
  (user: 'tim_vr', text: 'die oogjes 🥺', likes: 1755, age: '5u'),
  (user: 'sophie', text: 'Ik kan dit 100x kijken', likes: 932, age: '2u'),
  (user: 'kattenmama', text: 'Wat een plaatje! Hoe oud is ze?', likes: 611, age: '8u'),
  (user: 'bram', text: 'POV: je zegt dat je even 5 min scrollt', likes: 498, age: '4u'),
  (user: 'julia.m', text: 'stuur dit naar iemand die een kat nodig heeft', likes: 377, age: '1d'),
  (user: 'ruben', text: 'het geluid erbij 😂', likes: 204, age: '6u'),
  (user: 'anna', text: 'ik wil er ook een', likes: 150, age: '2d'),
];

const _adComments = <Comment>[
  (user: 'lotte.vd', text: 'waarom liet mijn hand net zelf mijn telefoon los 😭', likes: 2841, age: '2u'),
  (user: 'fleur', text: 'ik scrolde 10 keer en ineens lag mijn telefoon op de grond??', likes: 2210, age: '12m'),
  (user: 'daan_04', text: 'Deze reclame komt elke keer precies als ik dorst heb', likes: 1203, age: '5u'),
  (user: 'noor.x', text: 'okay fine ik ga er een halen', likes: 877, age: '1u'),
  (user: 'milan', text: 'Cola Zero > alles', likes: 412, age: '3u'),
  (user: 'sanne.b', text: 'het geluid van dat flesje 🤤', likes: 356, age: '6u'),
];

/// Picks [n] comments from [pool], starting at [from], so posts don't all show the same thread.
Iterable<Comment> _pick(List<Comment> pool, int from, [int n = 6]) =>
    [for (var i = 0; i < n; i++) pool[(from + i) % pool.length]];

final catPosts = [
  Post(mixkitId: 1543, user: 'zwarte.kat.loki', caption: 'Loki laat zich alleen aaien als HIJ dat wil 🖤 #kat #zwartekat #catsoftiktok', sound: 'origineel geluid - zwarte.kat.loki', likes: 284300, commentCount: 1842, shares: 12400, saves: 18300, comments: _pick(_catComments, 0)),
  Post(mixkitId: 49058, user: 'coole.kat.karel', caption: 'Karel heeft vandaag geen zin in jullie 😎 #kat #grappig #voorjou', sound: 'Sneaky Snitch - Kevin MacLeod', likes: 1204000, commentCount: 9310, shares: 88100, saves: 64200, comments: _pick(_catComments, 2)),
  Post(mixkitId: 1545, user: 'sneeuwwitje.de.kat', caption: 'Ze is in het echt nog mooier ✨ #wittekat #blauweogen #katten', sound: 'origineel geluid - sneeuwwitje.de.kat', likes: 96400, commentCount: 703, shares: 2100, saves: 5400, comments: _pick(_catComments, 4)),
  Post(mixkitId: 26376, user: 'kittenkoorts', caption: 'Broertjes ruzie maar dan schattig 🥊🐾 #kittens #fyp', sound: 'Monkeys Spinning Monkeys - Kevin MacLeod', likes: 512700, commentCount: 3120, shares: 41800, saves: 29900, comments: _pick(_catComments, 1)),
  Post(mixkitId: 1547, user: 'duo.pip.en.pep', caption: 'Etenstijd is heilig in dit huis 😤🍽️ #katten #catsoftiktok', sound: 'origineel geluid - duo.pip.en.pep', likes: 43900, commentCount: 388, shares: 970, saves: 1800, comments: _pick(_catComments, 3)),
  Post(mixkitId: 1546, user: 'nachtkat', caption: 'Die blik als je de koelkast opendoet zonder hem iets te geven 👀 #kat #voorjou', sound: 'origineel geluid - nachtkat', likes: 731200, commentCount: 5402, shares: 30500, saves: 22100, comments: _pick(_catComments, 5)),
  Post(mixkitId: 6999, user: 'pluisje_de_kat', caption: 'Nieuw speeltje, 0 seconden later kapot 🧶 #kitten #kat', sound: 'Monkeys Spinning Monkeys - Kevin MacLeod', likes: 158000, commentCount: 1190, shares: 6300, saves: 7700, comments: _pick(_catComments, 6)),
  Post(mixkitId: 1544, user: 'kattenvanjoost', caption: 'Ze praat letterlijk terug 😭 wie heeft er ook zo een? #pratendekat #kat', sound: 'origineel geluid - kattenvanjoost', likes: 377500, commentCount: 4870, shares: 19200, saves: 15600, comments: _pick(_catComments, 7)),
  Post(mixkitId: 1541, user: 'katten.nl', caption: 'Kost €80, hij zit er 1x in en dan nooit meer 💀 #kattenhuisje #relatable', sound: 'origineel geluid - katten.nl', likes: 89100, commentCount: 912, shares: 4400, saves: 3900, comments: _pick(_catComments, 8)),
  Post(mixkitId: 1542, user: 'miauw.daily', caption: 'Dagelijkse dosis rust 🫶 #asmr #kat #ontspannen', sound: 'origineel geluid - miauw.daily', likes: 61300, commentCount: 455, shares: 1300, saves: 9800, comments: _pick(_catComments, 2)),
];

final adPosts = [
  Post(mixkitId: 5083, user: 'Coca-Cola', caption: 'Die eerste slok. 🧊 Pak er nu een. #CocaCola #IJskoud', sound: 'Gepromote muziek', likes: 48200, commentCount: 1204, shares: 3100, saves: 2200, comments: _pick(_adComments, 0), cta: 'Bestel nu', adCopy: 'IJSKOUD.\nALTIJD BINNEN\nHANDBEREIK.'),
  Post(mixkitId: 50522, user: 'Coca-Cola', caption: 'Hoor je dat? 🫧 #CocaCola #ProefHetMoment', sound: 'Gepromote muziek', likes: 91300, commentCount: 2033, shares: 5600, saves: 4100, comments: _pick(_adComments, 1), cta: 'Shop nu', adCopy: 'Hoor je dat?'),
  Post(mixkitId: 5093, user: 'Coca-Cola', caption: 'Psssht. Je weet precies hoe die smaakt. #CocaCola', sound: 'Gepromote muziek', likes: 23400, commentCount: 688, shares: 1200, saves: 950, comments: _pick(_adComments, 2), cta: 'Meer informatie', adCopy: 'Psssht.'),
  Post(mixkitId: 5085, user: 'Coca-Cola', caption: 'Samen is alles lekkerder. 2 + 1 gratis deze week 🥤 #CocaCola #Actie', sound: 'Gepromote muziek', likes: 67800, commentCount: 1517, shares: 8800, saves: 6300, comments: _pick(_adComments, 3), cta: 'Bekijk actie', adCopy: '2 + 1\nGRATIS'),
];
