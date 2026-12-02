import Foundation

extension Notification.Name {
  /// Posted before generation starts to commit any pending text edits.
  public static let commitTextEdits = Notification.Name("com.inspectorkit.commitTextEdits")
}
