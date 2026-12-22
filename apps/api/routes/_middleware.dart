import 'package:dart_frog/dart_frog.dart';
import 'package:muru_api/src/household_auth.dart';

/// Process-wide caregiver auth store (shared across /auth/*). REQ-AUTH-002
final HouseholdAuthMemory householdAuthStore = HouseholdAuthMemory();

/// CORS for Flutter Web + household auth DI. REQ-ADMIN-001 / REQ-AUTH-002
Handler middleware(Handler handler) {
  final withAuth = handler.use(
    provider<HouseholdAuthMemory>((_) => householdAuthStore),
  );
  return (context) async {
    if (context.request.method == HttpMethod.options) {
      return Response(
        statusCode: 204,
        headers: _corsHeaders(context.request.headers['origin']),
      );
    }
    final response = await withAuth(context);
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
