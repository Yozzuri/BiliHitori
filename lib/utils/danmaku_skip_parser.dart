import 'package:PiliPlus/grpc/bilibili/community/service/dm/v1.pb.dart'
    show DanmakuElem;

/// Parses Bilibili danmaku text for skip cues ("空降 6:12", "跳到 3:20",
/// "612号电梯直达" ...) and turns them into (startMs, endMs) skip ranges.
///
/// This mirrors the local danmaku parsing of the `BilibiliSponsorBlock-Danmaku`
/// project; it needs no server.
abstract final class DanmakuSkipParser {
  static const _keywords = <String>[
    '空降',
    '传送',
    '跳到',
    '跳过',
    '跳至',
    '进度条',
    '降落',
    '指路',
    '快进',
    '直达',
    '电梯',
    '正片',
    '号电梯',
  ];

  static List<(int, int)> parse(List<DanmakuElem> elems, int durationMs) {
    final result = <(int, int)>[];
    final seenEnds = <int>[];
    for (final e in elems) {
      final text = e.content.trim();
      if (text.isEmpty) continue;
      if (!_keywords.any(text.contains)) continue;
      final targetSeconds = _parseTargetSeconds(text);
      if (targetSeconds == null) continue;
      final startMs = e.progress;
      final endMs = targetSeconds * 1000;
      if (endMs <= startMs + 5000) continue;
      if (durationMs > 0 && endMs > durationMs) continue;
      if (seenEnds.any((x) => (x - endMs).abs() < 3000)) continue;
      seenEnds.add(endMs);
      result.add((startMs, endMs));
      if (result.length >= 60) break;
    }
    result.sort((a, b) => a.$1.compareTo(b.$1));
    return result;
  }

  static int? _parseTargetSeconds(String text) {
    // Convert simple Chinese numerals (一~九十九) to Arabic digits.
    text = text.replaceAllMapped(
      RegExp(r'[零一二三四五六七八九两壹贰叁肆伍陆柒捌玖十]+'),
      (m) => _cnNum(m.group(0)!),
    );

    // h:mm:ss or mm:ss
    var m = RegExp(
      r'(\d{1,2})\s*[:：]\s*(\d{1,2})(?:\s*[:：]\s*(\d{1,2}))?',
    ).firstMatch(text);
    if (m != null) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      final c = m.group(3);
      return c == null ? a * 60 + b : a * 3600 + b * 60 + int.parse(c);
    }

    // x小时y分z秒 / x分y秒 / x分 / x秒
    final h = RegExp(r'(\d{1,2})\s*(?:小时|个小时|h|H)').firstMatch(text);
    final min = RegExp(r'(\d{1,2})\s*(?:分钟|分)').firstMatch(text);
    final sec = RegExp(r'(\d{1,2})\s*(?:秒钟|秒)').firstMatch(text);
    if (h != null || min != null || sec != null) {
      final hours = h == null ? 0 : int.parse(h.group(1)!);
      final minutes = min == null ? 0 : int.parse(min.group(1)!);
      final seconds = sec == null ? 0 : int.parse(sec.group(1)!);
      final total = hours * 3600 + minutes * 60 + seconds;
      if (total > 0) return total;
    }

    // compact "612号电梯/直达" -> 6:12, "1234号" -> 12:34
    m = RegExp(r'(\d{2,4})\s*(?:号)?\s*(?:电梯|直达|列车|号线)').firstMatch(text);
    if (m != null) {
      final s = m.group(1)!;
      if (s.length == 3) {
        return int.parse(s[0]) * 60 + int.parse(s.substring(1));
      }
      if (s.length == 4) {
        return int.parse(s.substring(0, 2)) * 60 + int.parse(s.substring(2));
      }
    }
    return null;
  }

  static String _cnNum(String input) {
    const digits = <String, int>{
      '零': 0,
      '一': 1,
      '二': 2,
      '两': 2,
      '三': 3,
      '四': 4,
      '五': 5,
      '六': 6,
      '七': 7,
      '八': 8,
      '九': 9,
      '壹': 1,
      '贰': 2,
      '叁': 3,
      '肆': 4,
      '伍': 5,
      '陆': 6,
      '柒': 7,
      '捌': 8,
      '玖': 9,
    };
    final idx = input.indexOf('十');
    if (idx >= 0) {
      final left = idx == 0 ? 1 : (digits[input[idx - 1]] ?? 0);
      final right = idx == input.length - 1
          ? 0
          : (digits[input[idx + 1]] ?? 0);
      return '${left * 10 + right}';
    }
    if (input.length == 1) return '${digits[input] ?? 0}';
    // Fallback: concatenate single digits.
    final buf = StringBuffer();
    for (final ch in input.split('')) {
      buf.write(digits[ch] ?? '');
    }
    return buf.toString();
  }
}
