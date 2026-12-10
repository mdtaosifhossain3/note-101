/// REST endpoints of the notices API (see "Mock API" in the brief).
///
/// | Call                        | Returns                                 |
/// |-----------------------------|-----------------------------------------|
/// | GET  /notices               | 200 { server_time, notices: [...] }     |
/// | GET  /notices?filter=unread | 200 same shape, only is_read: false     |
/// | POST /notices/{id}/read     | 200 { id, is_read: true }               |
/// | POST /notices/{id}/unread   | 200 { id, is_read: false }  (extension) |
/// | POST /notices/read-all      | 200 { updated: <count> }                |
abstract final class NoticeApiPaths {
  /// Fictional base URL. Requests never leave the device: the mock adapter
  /// answers them. Swap the adapter to talk to a real server.
  static const baseUrl = 'https://api.notice101.mock/v1';

  static const notices = '/notices';
  static const readAll = '/notices/read-all';
  static const filterParam = 'filter';
  static const unreadFilterValue = 'unread';

  static String markRead(String id) =>
      '/notices/${Uri.encodeComponent(id)}/read';

  static String markUnread(String id) =>
      '/notices/${Uri.encodeComponent(id)}/unread';
}
