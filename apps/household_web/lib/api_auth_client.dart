import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:muru_auth/muru_auth.dart';

class ApiAuthResult {
  ApiAuthResult({
    required this.token,
    required this.userId,
    required this.householdId,
    required this.email,
    required this.isOwner,
    this.ownerUserId,
    this.planTier = 'free',
  });
  final String token;
  final String userId;
  final String householdId;
  final String email;
  final bool isOwner;
  final String? ownerUserId;
  final String planTier;
}

/// API caregiver auth when `MURU_API_BASE` is set. REQ-AUTH-001 / REQ-AUTH-002 / REQ-INV-001
class ApiAuthClient {
  ApiAuthClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) {
    final root =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root$path');
  }

  Future<ApiAuthResult?> register({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return _parseAuth(response.body);
    }
    if (response.statusCode == 409) {
      return login(email: email, password: password);
    }
    return null;
  }

  Future<ApiAuthResult?> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode != 200) return null;
    return _parseAuth(response.body);
  }

  Future<bool> requestReset({required String email}) async {
    final response = await _client.post(
      _uri('/auth/reset'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );
    return response.statusCode == 200;
  }

  Future<ApiAuthResult?> completeReset({
    required String token,
    required String newPassword,
  }) async {
    final response = await _client.post(
      _uri('/auth/reset'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': token, 'password': newPassword}),
    );
    if (response.statusCode != 200) return null;
    return _parseAuth(response.body);
  }

  Future<ApiAuthResult?> acceptInvite({
    required String code,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/auth/invite/accept'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'code': code,
        'email': email,
        'password': password,
      }),
    );
    if (response.statusCode != 200) return null;
    return _parseAuth(response.body);
  }

  /// Issue invite as authenticated Dueño. REQ-INV-001
  Future<({String code, String magicToken, String webLink})?> issueInvite({
    required String token,
    required String inviteeContact,
    String? inviteePhone,
  }) {
    return RemoteInviteClient(baseUrl: baseUrl, client: _client).issueInvite(
      token: token,
      inviteeContact: inviteeContact,
      inviteePhone: inviteePhone,
    );
  }

  ApiAuthResult? _parseAuth(String body) {
    final map = jsonDecode(body) as Map<String, dynamic>;
    final token = map['token'] as String?;
    final userId = map['userId'] as String?;
    final householdId = map['householdId'] as String?;
    final email = map['email'] as String? ?? '';
    final isOwner = map['isOwner'] == true;
    final ownerUserId = map['ownerUserId'] as String?;
    final planTier = '${map['planTier'] ?? 'free'}';
    if (token == null ||
        userId == null ||
        householdId == null ||
        !token.startsWith('hh-')) {
      return null;
    }
    return ApiAuthResult(
      token: token,
      userId: userId,
      householdId: householdId,
      email: email,
      isOwner: isOwner,
      ownerUserId: ownerUserId,
      planTier: planTier,
    );
  }
}
