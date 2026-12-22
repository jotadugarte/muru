import 'package:muru_domain/muru_domain.dart';

/// Web must not call Google/Apple push ports (D3-6′=A′ / REQ-WEB-001).
class WebNoExternalPushService extends ExternalCalendarPushService {
  WebNoExternalPushService._(this.googlePort, this.applePort)
      : super(google: googlePort, apple: applePort);

  factory WebNoExternalPushService() {
    final google = InMemoryExternalCalendar(ExternalCalendarProvider.google);
    final apple = InMemoryExternalCalendar(ExternalCalendarProvider.apple);
    return WebNoExternalPushService._(google, apple);
  }

  final InMemoryExternalCalendar googlePort;
  final InMemoryExternalCalendar applePort;
  int blockedPushCount = 0;

  @override
  Future<CalendarEvent> pushCreateOrUpdate(CalendarEvent event) async {
    // Keep in-app event; never invoke ports — phone pushes after LWW sync.
    blockedPushCount += 1;
    assert(blockedPushCount > 0, 'post: counted');
    return event;
  }

  bool get portsWereInvoked =>
      googlePort.created.isNotEmpty ||
      applePort.created.isNotEmpty ||
      googlePort.updated.isNotEmpty ||
      applePort.updated.isNotEmpty;
}
