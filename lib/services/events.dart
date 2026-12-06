/// Web build: no usage log at all (the native app kept a local-only one).
class EventLog {
  EventLog._();
  static final EventLog I = EventLog._();
  void log(String type, [String entityId = '', String label = '']) {}
}
