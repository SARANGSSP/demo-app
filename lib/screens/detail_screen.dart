import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../models/story.dart';
import '../models/comment.dart';
import '../services/hn_service.dart';
import '../widgets/comment_widget.dart';
import '../utils/html_utils.dart';
import '../utils/time_utils.dart';

class DetailScreen extends StatefulWidget {
  final Story story;

  const DetailScreen({super.key, required this.story});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _service = HnService();
  List<Comment> _comments = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final comments = await _service.fetchNestedComments(
        widget.story.kids,
        maxDepth: 3,
        maxPerLevel: 15,
      );
      setState(() => _comments = comments);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.story;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6EF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6600),
        foregroundColor: Colors.white,
        title: const Text(
          'Hacker News',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadComments,
          ),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFFFF6600),
        onRefresh: _loadComments,
        child: CustomScrollView(
          slivers: [
            // Story header
            SliverToBoxAdapter(
              child: _StoryHeader(story: story),
            ),
            const SliverToBoxAdapter(
              child: Divider(
                height: 1,
                thickness: 2,
                color: Color(0xFFFF6600),
              ),
            ),
            // Comments section
            if (_loading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFFF6600),
                  ),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text(_error!),
                      TextButton(
                        onPressed: _loadComments,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_comments.isEmpty)
              const SliverFillRemaining(
                child: Center(
                  child: Text(
                    'No comments yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => CommentWidget(
                    comment: _comments[index],
                    depth: 0,
                  ),
                  childCount: _comments.length,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StoryHeader extends StatelessWidget {
  final Story story;

  const _StoryHeader({required this.story});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: const Color(0xFFF6F6EF),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            story.title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          // Domain
          if (story.domain.isNotEmpty)
            Text(
              '(${story.domain})',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          const SizedBox(height: 8),
          // Meta row
          Wrap(
            spacing: 4,
            runSpacing: 2,
            children: [
              Text(
                '${story.score} points',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const Text('by', style: TextStyle(fontSize: 12, color: Colors.black38)),
              Text(
                story.by ?? 'unknown',
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFFFF6600),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                timeAgo(story.dateTime),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const Text('|', style: TextStyle(fontSize: 12, color: Colors.black38)),
              Text(
                '${story.descendants} comment${story.descendants == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
          // Self-post text
          if (story.text != null && story.text!.isNotEmpty) ...[
            const SizedBox(height: 12),
            HtmlText(html: story.text!),
          ],
        ],
      ),
    );
  }
}
