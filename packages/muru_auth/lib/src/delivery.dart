abstract class EmailDelivery {
  Future<void> sendMagicLink({required String to, required String token});
}

abstract class SmsDelivery {
  Future<void> sendMagicLink({required String to, required String token});
}

class FakeEmailDelivery implements EmailDelivery {
  final List<String> sent = [];
  @override
  Future<void> sendMagicLink({required String to, required String token}) async {
    sent.add('$to:$token');
  }
}

class FakeSmsDelivery implements SmsDelivery {
  final List<String> sent = [];
  @override
  Future<void> sendMagicLink({required String to, required String token}) async {
    sent.add('$to:$token');
  }
}
