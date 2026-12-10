/// What happened to a user action on a notice. The UI reacts to it:
/// [failed] shows the rollback toast with Retry, [ignored] shows nothing.
enum NoticeActionOutcome {
  /// The server accepted the change; the optimistic update stays.
  succeeded,

  /// Nothing to do: already in that state, or a duplicate tap while a save
  /// for the same notice was in flight.
  ignored,

  /// The save failed and the optimistic change was rolled back.
  failed,
}
