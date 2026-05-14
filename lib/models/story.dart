class Story {
  final int id;
  final String title;
  final String? url;
  final String? by;
  final int score;
  final int time;
  final int descendants;
  final List<int> kids;
  final String type;
  final String? text;

  Story({
    required this.id,
    required this.title,
    this.url,
    this.by,
    required this.score,
    required this.time,
    required this.descendants,
    required this.kids,
    required this.type,
    this.text,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    return Story(
      id: json['id'] as int,
      title: json['title'] as String? ?? '[no title]',
      url: json['url'] as String?,
      by: json['by'] as String?,
      score: json['score'] as int? ?? 0,
      time: json['time'] as int? ?? 0,
      descendants: json['descendants'] as int? ?? 0,
      kids: (json['kids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      type: json['type'] as String? ?? 'story',
      text: json['text'] as String?,
    );
  }

  String get domain {
    if (url == null) return '';
    try {
      final uri = Uri.parse(url!);
      return uri.host.replaceFirst('www.', '');
    } catch (_) {
      return '';
    }
  }

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(time * 1000);
}
