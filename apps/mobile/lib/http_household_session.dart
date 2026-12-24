import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:muru_domain/muru_domain.dart';

class HouseholdSessionInfo {
  HouseholdSessionInfo({
    required this.householdId,
    required this.planTier,
  });
  final HouseholdId householdId;
  final PlanTier planTier;
}

/// Resolve the signed-in household from a bearer token. REQ-AUTH-001
Future<HouseholdSessionInfo?> fetchHouseholdSession({
  required String baseUrl,
  required String token,
  http.Client? client,
}) async {
  final httpClient = client ?? http.Client();
  final root =
      baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
  final response = await httpClient.get(
    Uri.parse('$root/auth/session'),
    headers: {'Authorization': 'Bearer $token'},
  );
  if (response.statusCode != 200) return null;
  final map = jsonDecode(response.body) as Map<String, dynamic>;
  final householdId = '${map['householdId'] ?? ''}'.trim();
  if (householdId.isEmpty) return null;
  return HouseholdSessionInfo(
    householdId: HouseholdId(householdId),
    planTier: _planTierFromWire('${map['planTier'] ?? 'free'}'),
  );
}

PlanTier _planTierFromWire(String raw) {
  for (final tier in PlanTier.values) {
    if (tier.name == raw) return tier;
  }
  return PlanTier.free;
}
