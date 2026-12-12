import 'package:dart_frog/dart_frog.dart';

/// CORS for Flutter Web admin console (ops-only). REQ-ADMIN-001
Handler middleware(Handler handler) {
  return (context) async {
    if (context.request.method == HttpMethod.options) {
      return Response(
        statusCode: 204,
        headers: _corsHeaders(context.request.headers['origin']),
      );
    }
    final response = await handler(context);
    return response.copyWith(
      headers: {
        ...response.headers,
        ..._corsHeaders(context.request.headers['origin']),
      },
    );
  };
}

Map<String, String> _corsHeaders(String? origin) {
  final allowed = origin == null || origin.isEmpty ? '*' : origin;
  return {
    'Access-Control-Allow-Origin': allowed,
    'Access-Control-Allow-Methods': 'GET, POST, PUT, OPTIONS',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Max-Age': '86400',
  };
}
