import 'package:flutter/material.dart';
import '../models/story.dart';
import '../services/hn_service.dart';
import '../widgets/story_tile.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _service = HnService();
  final List<Story> _stories = [];
  List<int> _ids = [];
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;
  int _page = 0;
  static const _pageSize = 20;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitial();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_loadingMore) {
      _loadMore();
    }
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _ids = await _service.fetchTopStoryIds();
      _page = 0;
      _stories.clear();
      await _loadPage();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _loadPage() async {
    final start = _page * _pageSize;
    final end = (start + _pageSize).clamp(0, _ids.length);
    if (start >= _ids.length) return;

    final batch = _ids.sublist(start, end);
    final futures = batch.map((id) => _service.fetchStory(id));
    final results = await Future.wait(futures);
    final valid = results.whereType<Story>().toList();
    setState(() {
      _stories.addAll(valid);
      _page++;
    });
  }

  Future<void> _loadMore() async {
    if (_loadingMore) return;
    setState(() => _loadingMore = true);
    await _loadPage();
    setState(() => _loadingMore = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6EF), // classic HN cream
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6600),
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              color: Colors.white,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: const Center(
                child: Text(
                  'Y',
                  style: TextStyle(
                    color: Color(0xFFFF6600),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const Text(
              'Hacker News',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadInitial,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: Color(0xFFE8E8E8)),
        itemBuilder: (_, __) => const _ShimmerTile(),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadInitial,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFFFF6600),
      onRefresh: _loadInitial,
      child: ListView.separated(
        controller: _scrollController,
        itemCount: _stories.length + (_loadingMore ? 1 : 0),
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: Color(0xFFE8E8E8)),
        itemBuilder: (context, index) {
          if (index >= _stories.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF6600),
                  strokeWidth: 2,
                ),
              ),
            );
          }
          final story = _stories[index];
          return StoryTile(
            story: story,
            rank: index + 1,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailScreen(story: story),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  const _ShimmerTile();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 14,
                  color: Colors.grey[300],
                ),
                const SizedBox(height: 6),
                Container(
                  height: 11,
                  width: 200,
                  color: Colors.grey[200],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
