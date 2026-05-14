class Comment {
  final int id;
  final String? by;
  final String? text;
  final int time;
  final List<int> kids;
  final bool deleted;
  final bool dead;
  List<Comment> children;

  Comment({
    required this.id,
    this.by,
    this.text,
    required this.time,
    required this.kids,
    required this.deleted,
    required this.dead,
    this.children = const [],
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as int,
      by: json['by'] as String?,
      text: json['text'] as String?,
      time: json['time'] as int? ?? 0,
      kids: (json['kids'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      deleted: json['deleted'] as bool? ?? false,
      dead: json['dead'] as bool? ?? false,
    );
  }

  DateTime get dateTime =>
      DateTime.fromMillisecondsSinceEpoch(time * 1000);

  bool get isVisible => !deleted && !dead && by != null;
}
