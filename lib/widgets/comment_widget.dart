import 'package:flutter/material.dart';
import '../models/comment.dart';
import '../utils/html_utils.dart';
import '../utils/time_utils.dart';

/// Depth-indented, collapsible comment widget. Renders children recursively.
class CommentWidget extends StatefulWidget {
  final Comment comment;
  final int depth;

  const CommentWidget({
    super.key,
    required this.comment,
    required this.depth,
  });

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  bool _collapsed = false;

  // Indent colours cycle for visual nesting depth
  static const _indentColors = [
    Color(0xFFFF6600),
    Color(0xFF336699),
    Color(0xFF00994C),
    Color(0xFFCC3333),
    Color(0xFF996600),
  ];

  Color get _indentColor =>
      _indentColors[widget.depth % _indentColors.length];

  @override
  Widget build(BuildContext context) {
    final comment = widget.comment;
    final indent = widget.depth * 16.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _collapsed = !_collapsed),
          child: Container(
            color: widget.depth % 2 == 0
                ? const Color(0xFFF6F6EF)
                : const Color(0xFFEEEEE6),
            padding: EdgeInsets.only(
              left: indent + 12,
              right: 12,
              top: 8,
              bottom: _collapsed ? 8 : 4,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Depth indicator bar
                if (widget.depth > 0)
                  Container(
                    width: 2,
                    height: _collapsed ? 16 : null,
                    constraints: _collapsed
                        ? null
                        : const BoxConstraints(minHeight: 16),
                    color: _indentColor.withOpacity(0.5),
                    margin: const EdgeInsets.only(right: 8, top: 2),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Author + time header
                      Row(
                        children: [
                          const Icon(
                            Icons.arrow_drop_up,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            comment.by ?? 'unknown',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _indentColor,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            timeAgo(comment.dateTime),
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          const Spacer(),
                          if (comment.kids.isNotEmpty)
                            Text(
                              _collapsed
                                  ? '[+${comment.kids.length}]'
                                  : '[-]',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                        ],
                      ),
                      // Comment body
                      if (!_collapsed) ...[
                        const SizedBox(height: 4),
                        HtmlText(html: comment.text ?? ''),
                        const SizedBox(height: 6),
                        const Text(
                          'reply',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Divider
        if (!_collapsed)
          Divider(
            height: 1,
            indent: indent + 12,
            color: const Color(0xFFE8E8E8),
          ),
        // Recursive children
        if (!_collapsed)
          ...comment.children.map(
            (child) => CommentWidget(
              comment: child,
              depth: widget.depth + 1,
            ),
          ),
      ],
    );
  }
}
