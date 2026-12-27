import SwiftUI

/// How often a drag-scrubbed number field writes through its binding while the drag is under way.
///
/// A scrub moves the value on every pointer event, and each write reaches the host, which may
/// redraw a canvas or save a document. The field shows each new value at once, but sends the
/// host at most one value per `inspectorScrubWriteInterval` (one display frame by default), the
/// newest, and always sends the last one when the drag ends. A value equal to the one last sent
/// is never sent again, so a fine (⌥) scrub that hasn't moved a whole step writes nothing.
/// `.zero` sends every change as it happens.
extension EnvironmentValues {
  /// The shortest time between two writes of a scrubbed value (see `ScrubWriteCoalescer`).
  @Entry public var inspectorScrubWriteInterval: Duration = .seconds(1) / 60
}

extension View {
  /// Sets how often drag-scrubbed number fields in this view write while scrubbed
  /// (`EnvironmentValues.inspectorScrubWriteInterval`).
  public func inspectorScrubWriteInterval(_ interval: Duration) -> some View {
    environment(\.inspectorScrubWriteInterval, interval)
  }
}

/// One scrub's writes, coalesced: the first change goes out at once, later ones at most once per
/// `interval` (the newest of them), and `finish()` sends the last one straight away. A value
/// equal to the one last written is dropped.
@MainActor
final class ScrubWriteCoalescer<Value: Equatable> {
  private let now: () -> ContinuousClock.Instant
  private var lastWritten: Value?
  private var lastWriteTime: ContinuousClock.Instant?
  private var pending: Value?
  private var write: ((Value) -> Void)?
  private var flushTask: Task<Void, Never>?

  init(now: @escaping () -> ContinuousClock.Instant = { ContinuousClock.now }) {
    self.now = now
  }

  /// Whether a value is waiting for its turn to be written.
  var hasPending: Bool { pending != nil }

  /// Starts a scrub from `value`, the value the binding holds now: it is never written again.
  func begin(from value: Value) {
    flushTask?.cancel()
    flushTask = nil
    pending = nil
    lastWritten = value
    lastWriteTime = nil
  }

  /// A new scrubbed value: written now if `interval` has passed since the last write, otherwise
  /// held (replacing any older held value) and written once it has.
  func submit(_ value: Value, interval: Duration, write: @escaping (Value) -> Void) {
    self.write = write
    guard value != lastWritten else {
      // Back to what the host already has: nothing newer needs to go out.
      pending = nil
      return
    }
    let time = now()
    if let lastWriteTime, time - lastWriteTime < interval {
      pending = value
      scheduleFlush(after: interval - (time - lastWriteTime))
    } else {
      send(value, at: time)
    }
  }

  /// The drag ended: writes the held value, if any, now.
  func finish() {
    flushTask?.cancel()
    flushTask = nil
    if let pending { send(pending, at: now()) }
    lastWriteTime = nil
  }

  private func send(_ value: Value, at time: ContinuousClock.Instant) {
    pending = nil
    lastWritten = value
    lastWriteTime = time
    write?(value)
  }

  private func scheduleFlush(after delay: Duration) {
    guard flushTask == nil else { return }
    flushTask = Task { @MainActor [weak self] in
      try? await Task.sleep(for: delay)
      guard !Task.isCancelled, let self else { return }
      self.flushTask = nil
      if let pending = self.pending { self.send(pending, at: self.now()) }
    }
  }
}
