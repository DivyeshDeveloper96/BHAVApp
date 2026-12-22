/// Sample content copied from the Stitch design so the screen can be reviewed.
/// Image URLs are empty on purpose: the widget shows a placeholder.
/// Replace with API data (including images) when the Home endpoint is available.
class ClassItem {
  final String title;
  final String meta;
  final String duration;
  final String imageUrl;
  const ClassItem(this.title, this.meta, this.duration, this.imageUrl);
}

enum YatraTag { openForSeva, limitedSeats }

class YatraItem {
  final String title;
  final String dates;
  final YatraTag tag;
  final String imageUrl;
  const YatraItem(this.title, this.dates, this.tag, this.imageUrl);
}

class HomeSampleData {
  const HomeSampleData._();

  static const classes = <ClassItem>[
    ClassItem(
      'Nectar of Devotion - Ch. 12',
      '14 Apr 2026 • Bhakti Yoga',
      '48:15',
      '',
    ),
    ClassItem(
      'Bhagavad Gita 7.1 Katha',
      '11 Apr 2026 • Gita Discourse',
      '35:20',
      '',
    ),
    ClassItem(
      'Sri Damodarashtakam Purport',
      '08 Apr 2026 • Bhajan Purport',
      '52:10',
      '',
    ),
  ];

  static const yatras = <YatraItem>[
    YatraItem(
      'Vrindavan Dham Parikrama',
      'Oct 25 – Nov 24, 2026',
      YatraTag.openForSeva,
      '',
    ),
    YatraItem(
      'Sacred Badrikashram Yatra',
      'June 10 – June 18, 2026',
      YatraTag.limitedSeats,
      '',
    ),
  ];
}
