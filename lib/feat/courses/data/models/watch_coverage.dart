import 'dart:convert';
import 'dart:typed_data';

class WatchCoverage {
  WatchCoverage._(this._bytes);

  factory WatchCoverage.empty() => WatchCoverage._(Uint8List(0));

  factory WatchCoverage.decode(String encoded) {
    if (encoded.isEmpty) return WatchCoverage.empty();
    try {
      return WatchCoverage._(Uint8List.fromList(base64Decode(encoded)));
    } catch (_) {
      return WatchCoverage.empty();
    }
  }

  factory WatchCoverage.upTo(int seconds) {
    final coverage = WatchCoverage.empty();
    coverage.mark(0, seconds);
    return coverage;
  }

  Uint8List _bytes;
  int _count = -1;
  List<(int, int)>? _rangesCache;
  int _rangesLimit = -1;

  int get seconds {
    if (_count >= 0) return _count;
    var total = 0;
    for (final byte in _bytes) {
      var value = byte;
      while (value != 0) {
        value &= value - 1;
        total++;
      }
    }
    _count = total;
    return total;
  }

  bool has(int second) {
    if (second < 0) return false;
    final index = second >> 3;
    if (index >= _bytes.length) return false;
    return (_bytes[index] & (1 << (second & 7))) != 0;
  }

  bool mark(int from, int to) {
    if (to <= from) return false;
    final start = from < 0 ? 0 : from;
    final needed = (to + 7) >> 3;
    if (needed > _bytes.length) {
      final grown = Uint8List(needed)..setRange(0, _bytes.length, _bytes);
      _bytes = grown;
    }
    var changed = false;
    for (var second = start; second < to; second++) {
      final index = second >> 3;
      final bit = 1 << (second & 7);
      if ((_bytes[index] & bit) == 0) {
        _bytes[index] |= bit;
        changed = true;
      }
    }
    if (changed) {
      _count = -1;
      _rangesCache = null;
    }
    return changed;
  }

  List<(int, int)> ranges(int limit) {
    final cached = _rangesCache;
    if (cached != null && _rangesLimit == limit) return cached;
    final result = <(int, int)>[];
    final end = limit < _bytes.length * 8 ? limit : _bytes.length * 8;
    var start = -1;
    for (var second = 0; second < end; second++) {
      if (has(second)) {
        if (start == -1) start = second;
      } else if (start != -1) {
        result.add((start, second));
        start = -1;
      }
    }
    if (start != -1) result.add((start, end));
    _rangesCache = result;
    _rangesLimit = limit;
    return result;
  }

  String encode() => _bytes.isEmpty ? '' : base64Encode(_bytes);
}
