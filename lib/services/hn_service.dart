import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/story.dart';
import '../models/comment.dart';

class HnService {
  static const _base = 'https://hacker-news.firebaseio.com/v0';

  // Fetch the list of top story IDs (returns up to 500)
  Future<List<int>> fetchTopStoryIds() async {
    final res = await http.get(Uri.parse('$_base/topstories.json'));
    if (res.statusCode != 200) throw Exception('Failed to load top stories');
    final List<dynamic> ids = jsonDecode(res.body);
    return ids.cast<int>();
  }

  // Fetch a single item (story or comment) by ID
  Future<Map<String, dynamic>?> fetchItem(int id) async {
    final res = await http.get(Uri.parse('$_base/item/$id.json'));
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body);
    if (data == null) return null;
    return data as Map<String, dynamic>;
  }

  Future<Story?> fetchStory(int id) async {
    final data = await fetchItem(id);
    if (data == null) return null;
    return Story.fromJson(data);
  }

  Future<Comment?> fetchComment(int id) async {
    final data = await fetchItem(id);
    if (data == null) return null;
    return Comment.fromJson(data);
  }

  /// Fetch first-level comments for a story. Pass [maxComments] to limit.
  Future<List<Comment>> fetchComments(
    List<int> ids, {
    int maxComments = 30,
  }) async {
    final limited = ids.take(maxComments).toList();
    final futures = limited.map((id) => fetchComment(id));
    final results = await Future.wait(futures);
    return results.whereType<Comment>().where((c) => c.isVisible).toList();
  }

  /// Recursively fetch nested comments up to [maxDepth] levels deep.
  Future<List<Comment>> fetchNestedComments(
    List<int> ids, {
    int depth = 0,
    int maxDepth = 3,
    int maxPerLevel = 10,
  }) async {
    if (ids.isEmpty || depth > maxDepth) return [];
    final limited = ids.take(maxPerLevel).toList();
    final futures = limited.map((id) => fetchComment(id));
    final results = await Future.wait(futures);
    final comments =
        results.whereType<Comment>().where((c) => c.isVisible).toList();

    // Recursively load children
    for (final comment in comments) {
      if (comment.kids.isNotEmpty) {
        comment.children = await fetchNestedComments(
          comment.kids,
          depth: depth + 1,
          maxDepth: maxDepth,
          maxPerLevel: maxPerLevel,
        );
      }
    }
    return comments;
  }
}
