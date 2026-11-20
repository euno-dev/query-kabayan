import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

enum ServerHealth { ok, databaseProblem, offline }

/// All communication with the Node.js API. Flutter never talks to MySQL.
class ApiService {
  static const bool publicMode = bool.fromEnvironment('PUBLIC_MODE', defaultValue: false);
  static const String _guestTokenKey = 'query_kabayan_guest_session';

  ApiService({String? baseUrl})
      : baseUrl = baseUrl ?? (publicMode
          ? const String.fromEnvironment('API_BASE_URL', defaultValue: '')
          : const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://127.0.0.1:3000'));

  final String baseUrl;
  String? _guestToken;

  /// Return the player ID belonging to THIS browser, creating a guest on first play.
  /// Guest credentials are kept in on-device app storage, not in source code.
  Future<int> ensureGuest() async {
    if (!publicMode) return 1; // keep the existing offline demonstration unchanged
    final prefs = await SharedPreferences.getInstance();
    _guestToken = prefs.getString(_guestTokenKey);
    if (_guestToken != null) {
      try {
        final current = await _request('GET', '/api/guests/me');
        return (current['playerId'] as num).toInt();
      } on ApiException catch (e) {
        if (e.statusCode != 401) rethrow;
        _guestToken = null; // expired/revoked session; new guest will have new progress
        await prefs.remove(_guestTokenKey);
      }
    }
    final created = await _request('POST', '/api/guests');
    final token = created['token'] as String;
    _guestToken = token;
    await prefs.setString(_guestTokenKey, token);
    return (created['playerId'] as num).toInt();
  }


  Future<Map<String, dynamic>> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_guestToken != null) headers['Authorization'] = 'Bearer $_guestToken';
    http.Response res;
    try {
      if (method == 'GET') {
        res = await http.get(uri, headers: headers).timeout(const Duration(seconds: 10));
      } else if (method == 'PUT') {
        res = await http.put(uri, headers: headers, body: jsonEncode(body ?? <String, dynamic>{})).timeout(const Duration(seconds: 10));
      } else {
        res = await http.post(uri, headers: headers, body: jsonEncode(body ?? <String, dynamic>{})).timeout(const Duration(seconds: 15));
      }
    } catch (_) {
      throw ApiException(publicMode
          ? 'Cannot reach the online game server. Check your connection and try again.'
          : 'Cannot reach the game server at $baseUrl. Start the backend (npm start) and try again.');
    }
    Map<String, dynamic> data;
    try {
      data = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('The server sent an unreadable response.', statusCode: res.statusCode);
    }
    if (res.statusCode >= 400) {
      throw ApiException((data['message'] ?? 'Request failed (${res.statusCode}).').toString(), statusCode: res.statusCode);
    }
    return data;
  }

  /// ok = API and both databases fine. databaseProblem = the API answered but reported a problem
  /// (usually a MySQL password or service issue; see /api/health). offline = nothing answered.
  Future<ServerHealth> health() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/health')).timeout(const Duration(seconds: 5));
      return res.statusCode == 200 ? ServerHealth.ok : ServerHealth.databaseProblem;
    } catch (_) {
      return ServerHealth.offline;
    }
  }

  Future<Progress?> getProgress(int playerId) async {
    try {
      final j = await _request('GET', '/api/progress/$playerId');
      final p = j['player'] as Map<String, dynamic>;
      return Progress(
        displayName: p['displayName'] as String,
        avatarChoice: p['avatarChoice'] as String,
        challenges: (j['challenges'] as List).map((e) {
          final m = e as Map<String, dynamic>;
          return ChallengeProgress(
            challengeId: (m['challengeId'] as num).toInt(),
            isCompleted: m['isCompleted'] == true,
            solutionRevealed: m['solutionRevealed'] == true,
            score: (m['score'] as num).toInt(),
          );
        }).toList(),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<void> saveProfile(int playerId, String name, String avatar) async {
    await _request('PUT', '/api/players/$playerId/profile', body: {'displayName': name, 'avatarChoice': avatar});
  }

  Future<List<CourseChallenge>> getCourse() async {
    final j = await _request('GET', '/api/chapters');
    final out = <CourseChallenge>[];
    for (final ch in j['chapters'] as List) {
      for (final c in (ch as Map<String, dynamic>)['challenges'] as List) {
        final m = c as Map<String, dynamic>;
        out.add(CourseChallenge(
          challengeId: (m['challengeId'] as num).toInt(),
          title: m['title'] as String,
          concept: m['concept'] as String,
        ));
      }
    }
    return out;
  }

  Future<List<SchemaTable>> getSchema() async {
    final j = await _request('GET', '/api/schema');
    return (j['tables'] as List).map((t) {
      final m = t as Map<String, dynamic>;
      return SchemaTable(
        name: m['name'] as String,
        columns: (m['columns'] as List).map((c) {
          final cm = c as Map<String, dynamic>;
          return SchemaColumn(
            name: cm['name'] as String,
            type: cm['type'] as String,
            isPrimaryKey: cm['isPrimaryKey'] == true,
            references: cm['references'] as String?,
          );
        }).toList(),
      );
    }).toList();
  }

  Future<ChallengeBundle> getChallenge(int challengeId, int playerId) async {
    final j = await _request('GET', '/api/challenges/$challengeId?playerId=$playerId');
    return ChallengeBundle.fromJson(j);
  }

  Future<HintResponse> useHint(int challengeId, int playerId) async {
    final j = await _request('POST', '/api/challenges/$challengeId/hint', body: {'playerId': playerId});
    return HintResponse.fromJson(j);
  }

  Future<ExecuteResponse> execute(int challengeId, int playerId, String sql) async {
    final j = await _request('POST', '/api/challenges/$challengeId/execute', body: {'playerId': playerId, 'sql': sql});
    return ExecuteResponse.fromJson(j);
  }
}
