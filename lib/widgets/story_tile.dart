import 'package:flutter/material.dart';
import '../models/story.dart';
import '../utils/time_utils.dart';

class StoryTile extends StatelessWidget {
  final Story story;
  final int rank;
  final VoidCallback onTap;

  const StoryTile({
    super.key,
    required this.story,
    required this.rank,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: const Color(0xFFF6F6EF),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rank number
            SizedBox(
              width: 26,
              child: Text(
                '$rank.',
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                  height: 1.6,
                ),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(width: 6),
            // Arrow icon
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: Icon(
                Icons.arrow_drop_up,
                size: 18,
                color: Colors.grey,
              ),
            ),
            const SizedBox(width: 2),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + domain
                  RichText(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [
                        TextSpan(
                          text: story.title,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                        ),
                        if (story.domain.isNotEmpty)
                          TextSpan(
                            text: '  (${story.domain})',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 3),
                  // Meta line
                  Text(
                    '${story.score} points by ${story.by ?? 'unknown'}  '
                    '${timeAgo(story.dateTime)}  |  '
                    '${story.descendants} comment${story.descendants == 1 ? '' : 's'}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black45,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
