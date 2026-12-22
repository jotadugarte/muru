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

  Future<({String code, String magicToken, String webLink})?> issueInvite({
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
    final map = jsonDecode(response.body) as Map<String, dynamic>;
    final code = map['code'] as String?;
    final magic = map['magicToken'] as String?;
    final link = map['webLink'] as String?;
    if (code == null || magic == null || link == null) return null;
    return (code: code, magicToken: magic, webLink: link);
  }
}
