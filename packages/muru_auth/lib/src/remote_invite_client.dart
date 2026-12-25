import 'dart:convert';

import 'package:http/http.dart' as http;

/// Issues invites through `/auth/invite/issue` for API-first clients. REQ-INV-001
class RemoteInviteClient {
  RemoteInviteClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Uri _uri(String path) {
    final root =
        baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root$path');
  }

  Future<({String code})?> issueInvite({
    required String token,
    required String inviteeContact,
    String? inviteePhone,
  }) async {
    final body = <String, Object?>{
      'inviteeContact': inviteeContact,
      if (inviteePhone != null && inviteePhone.isNotEmpty)
        'inviteePhone': inviteePhone,
    };
    final response = await _client.post(
      _uri('/auth/invite/issue'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    if (response.statusCode != 200) return null;
    final decoded = jsonDecode(response.body);
    if (decoded is! Map) return null;
    final code = decoded['code'];
    if (code is! String || code.isEmpty) return null;
    return (code: code);
  }
}
