import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

/// Converts basic HTML (as returned by HN API) to Flutter widgets.
/// Handles: <p>, <br>, <i>, <b>, <a>, <pre>, <code>, <blockquote>
class HtmlText extends StatelessWidget {
  final String html;
  final double fontSize;

  const HtmlText({super.key, required this.html, this.fontSize = 13});

  @override
  Widget build(BuildContext context) {
    if (html.isEmpty) return const SizedBox.shrink();
    final spans = _parseHtml(html, fontSize);
    return RichText(
      text: TextSpan(
        style: TextStyle(
          color: Colors.black87,
          fontSize: fontSize,
          height: 1.5,
        ),
        children: spans,
      ),
    );
  }
}

List<InlineSpan> _parseHtml(String html, double fontSize) {
  // Decode common HTML entities
  String text = html
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#x27;', "'")
      .replaceAll('&#x2F;', '/')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&#62;', '>')
      .replaceAll('&#60;', '<')
      .replaceAll('<p>', '\n\n')
      .replaceAll('</p>', '')
      .replaceAll('<br>', '\n')
      .replaceAll('<br/>', '\n')
      .replaceAll('<br />', '\n');

  final spans = <InlineSpan>[];
  final re = RegExp(
    r'(<b>.*?</b>)|(<i>.*?</i>)|(<code>.*?</code>)|'
    r'(<pre>.*?</pre>)|(<blockquote>.*?</blockquote>)|'
    r'(<a\s[^>]*>.*?</a>)|(<[^>]+>)',
    dotAll: true,
  );

  int lastEnd = 0;
  for (final match in re.allMatches(text)) {
    // Plain text before tag
    if (match.start > lastEnd) {
      spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
    }
    final tag = match.group(0)!;

    if (tag.startsWith('<b>')) {
      final inner = tag.replaceAll(RegExp(r'</?b>'), '');
      spans.add(TextSpan(
        text: inner,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ));
    } else if (tag.startsWith('<i>')) {
      final inner = tag.replaceAll(RegExp(r'</?i>'), '');
      spans.add(TextSpan(
        text: inner,
        style: const TextStyle(fontStyle: FontStyle.italic),
      ));
    } else if (tag.startsWith('<code>')) {
      final inner = tag.replaceAll(RegExp(r'</?code>'), '');
      spans.add(TextSpan(
        text: inner,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: fontSize - 1,
          backgroundColor: const Color(0xFFEEEEEE),
          color: Colors.black87,
        ),
      ));
    } else if (tag.startsWith('<pre>')) {
      final inner = tag.replaceAll(RegExp(r'</?pre>'), '');
      spans.add(TextSpan(
        text: '\n$inner\n',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: fontSize - 1,
          backgroundColor: const Color(0xFFEEEEEE),
          color: Colors.black87,
        ),
      ));
    } else if (tag.startsWith('<blockquote>')) {
      final inner = tag.replaceAll(RegExp(r'</?blockquote>'), '');
      spans.add(TextSpan(
        text: '> $inner',
        style: const TextStyle(
          color: Colors.black54,
          fontStyle: FontStyle.italic,
        ),
      ));
    } else if (tag.startsWith('<a ')) {
      final hrefMatch = RegExp(r'href="([^"]*)"').firstMatch(tag);
      final href = hrefMatch?.group(1) ?? '';
      final inner =
          tag.replaceAll(RegExp(r'<a[^>]*>'), '').replaceAll('</a>', '');
      spans.add(TextSpan(
        text: inner,
        style: const TextStyle(
          color: Color(0xFF336699),
          decoration: TextDecoration.underline,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            // URL handling — caller can extend via callback if needed
          },
      ));
    }
    // All other tags are stripped
    lastEnd = match.end;
  }

  // Remaining text
  if (lastEnd < text.length) {
    spans.add(TextSpan(text: text.substring(lastEnd)));
  }

  return spans;
}
