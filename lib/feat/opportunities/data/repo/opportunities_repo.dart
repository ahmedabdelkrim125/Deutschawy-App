import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/opportunity_filters.dart';
import '../models/opportunity_model.dart';

class OpportunitiesException implements Exception {
  const OpportunitiesException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _CacheEntry {
  const _CacheEntry(this.items, this.savedAt);

  final List<OpportunityModel> items;
  final DateTime savedAt;
}

class OpportunitiesRepo {
  OpportunitiesRepo({http.Client? client}) : _client = client ?? http.Client();

  static const String _baHost = 'rest.arbeitsagentur.de';
  static const String _baPath = '/jobboerse/jobsuche-service/pc/v4/app/jobs';
  static const String _baKey = 'jobboerse-jobsuche';
  static const String _baDetailUrl =
      'https://www.arbeitsagentur.de/jobsuche/jobdetail/';
  static const String _remoteHost = 'remotive.com';
  static const String _remotePath = '/api/remote-jobs';
  static const Duration _remoteTtl = Duration(minutes: 15);
  static const Duration _timeout = Duration(seconds: 20);
  static const String _persistentCachePrefix = 'opportunity_http_cache_';

  static const List<String> _egyptFriendly = [
    'worldwide',
    'anywhere',
    'global',
    'international',
    'egypt',
    'emea',
    'africa',
    'middle east',
    'mena',
  ];

  final http.Client _client;
  final Map<String, _CacheEntry> _remoteCache = {};
  bool lastResponseWasStale = false;

  Future<List<OpportunityModel>> fetchAusbildung({
    String? keyword,
    required int withinDays,
  }) async {
    lastResponseWasStale = false;
    final params = <String, String>{
      'angebotsart': '4',
      'page': '1',
      'size': '40',
      'pav': 'false',
      'veroeffentlichtseit': withinDays.clamp(0, 100).toString(),
    };
    final text = keyword?.trim() ?? '';
    if (text.isNotEmpty) params['was'] = text;

    final uri = Uri.https(_baHost, _baPath, params);
    final data = await _requestJson(uri, {
      'X-API-Key': _baKey,
      'Accept': 'application/json',
    });
    final list = data is Map<String, dynamic> ? data['stellenangebote'] : null;
    if (list is! List) return const [];

    final items = <OpportunityModel>[];
    for (final entry in list) {
      if (entry is Map<String, dynamic>) {
        final item = _parseAusbildung(entry);
        if (item != null) items.add(item);
      }
    }
    _sortByNewest(items);
    return items;
  }

  Future<List<OpportunityModel>> fetchRemote({
    required RemoteField field,
    required int withinDays,
    required bool egyptOnly,
  }) async {
    lastResponseWasStale = false;
    final all = await _loadRemote(field);
    final now = DateTime.now();
    final items = all.where((item) {
      final days = item.daysAgo(now);
      if (days != null && days > withinDays) return false;
      if (egyptOnly && !_openToEgypt(item.location)) return false;
      return true;
    }).toList();
    _sortByNewest(items);
    return items;
  }

  Future<List<OpportunityModel>> _loadRemote(RemoteField field) async {
    final cached = _remoteCache[field.name];
    if (cached != null &&
        DateTime.now().difference(cached.savedAt) < _remoteTtl) {
      return cached.items;
    }

    final params = switch (field) {
      RemoteField.callCenter => {'category': 'customer-support'},
      RemoteField.translation => {'search': 'translat'},
      RemoteField.german => {'search': 'german'},
    };

    final uri = Uri.https(_remoteHost, _remotePath, params);
    final data = await _requestJson(uri, const {'Accept': 'application/json'});
    final list = data is Map<String, dynamic> ? data['jobs'] : null;
    final items = <OpportunityModel>[];
    if (list is List) {
      for (final entry in list) {
        if (entry is Map<String, dynamic>) {
          final item = _parseRemote(entry);
          if (item != null) items.add(item);
        }
      }
    }

    _remoteCache[field.name] = _CacheEntry(items, DateTime.now());
    return items;
  }

  Future<dynamic> _requestJson(Uri uri, Map<String, String> headers) async {
    final preferences = await SharedPreferences.getInstance();
    final cacheKey =
        '$_persistentCachePrefix${base64Url.encode(utf8.encode(uri.toString()))}';
    final rawCache = preferences.getString(cacheKey);
    String? cachedBody;
    DateTime? cachedAt;
    if (rawCache != null) {
      final decodedCache = jsonDecode(rawCache);
      if (decodedCache is Map<String, dynamic>) {
        cachedBody = decodedCache['body'] as String?;
        cachedAt = DateTime.tryParse(decodedCache['savedAt'] as String? ?? '');
      }
    }

    if (cachedBody != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _remoteTtl) {
      return jsonDecode(cachedBody);
    }

    late final http.Response response;
    try {
      response = await _client.get(uri, headers: headers).timeout(_timeout);
    } catch (_) {
      if (cachedBody != null) {
        lastResponseWasStale = true;
        return jsonDecode(cachedBody);
      }
      rethrow;
    }

    if (response.statusCode != 200) {
      if (cachedBody == null) {
        throw OpportunitiesException('HTTP ${response.statusCode}');
      }
      lastResponseWasStale = true;
      return jsonDecode(cachedBody);
    }

    final body = utf8.decode(response.bodyBytes);
    final data = jsonDecode(body);
    await preferences.setString(
      cacheKey,
      jsonEncode({'savedAt': DateTime.now().toIso8601String(), 'body': body}),
    );
    return data;
  }

  OpportunityModel? _parseAusbildung(Map<String, dynamic> json) {
    final refnr = (json['refnr'] ?? json['referenznummer'])?.toString();
    final title = (json['beruf'] ?? json['titel'])?.toString();
    if (refnr == null || title == null) return null;

    final place = json['arbeitsort'];
    final city = place is Map ? place['ort']?.toString() : null;
    final region = place is Map ? place['region']?.toString() : null;
    final location = [
      if (city != null && city.isNotEmpty) city,
      if (region != null && region.isNotEmpty && region != city) region,
    ].join(', ');

    return OpportunityModel(
      id: refnr,
      title: title,
      company: json['arbeitgeber']?.toString() ?? '',
      location: location.isEmpty ? 'Deutschland' : location,
      url: '$_baDetailUrl$refnr',
      kind: OpportunityKind.ausbildung,
      publishedAt: DateTime.tryParse(
        json['aktuelleVeroeffentlichungsdatum']?.toString() ?? '',
      ),
      startDate: DateTime.tryParse(json['eintrittsdatum']?.toString() ?? ''),
    );
  }

  OpportunityModel? _parseRemote(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    final title = json['title']?.toString();
    final url = json['url']?.toString();
    if (id == null || title == null || url == null) return null;

    final location = (json['candidate_required_location'] ?? '')
        .toString()
        .trim();
    final jobType = (json['job_type'] ?? '').toString().replaceAll('_', ' ');
    final category = (json['category'] ?? '').toString();

    return OpportunityModel(
      id: id,
      title: title,
      company: json['company_name']?.toString() ?? '',
      location: location.isEmpty ? 'Remote' : location,
      url: url,
      kind: OpportunityKind.remote,
      publishedAt: DateTime.tryParse(
        json['publication_date']?.toString() ?? '',
      ),
      tags: [
        if (jobType.isNotEmpty) jobType,
        if (category.isNotEmpty) category,
      ],
    );
  }

  bool _openToEgypt(String location) {
    final text = location.toLowerCase();
    if (text.isEmpty || text == 'remote') return true;
    return _egyptFriendly.any(text.contains);
  }

  void _sortByNewest(List<OpportunityModel> items) {
    final fallback = DateTime.fromMillisecondsSinceEpoch(0);
    items.sort(
      (a, b) =>
          (b.publishedAt ?? fallback).compareTo(a.publishedAt ?? fallback),
    );
  }

  void close() => _client.close();
}
