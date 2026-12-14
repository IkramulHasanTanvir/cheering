import UserNotifications

/// Downloads the push image (FCM sends it in `fcm_options.image`) and attaches
/// it to the notification. Needs `mutable-content: 1` in the APNs payload.
class NotificationService: UNNotificationServiceExtension {
  private var contentHandler: ((UNNotificationContent) -> Void)?
  private var bestAttempt: UNMutableNotificationContent?

  override func didReceive(
    _ request: UNNotificationRequest,
    withContentHandler contentHandler: @escaping (UNNotificationContent) -> Void
  ) {
    self.contentHandler = contentHandler
    bestAttempt = request.content.mutableCopy() as? UNMutableNotificationContent

    guard let content = bestAttempt,
          let options = request.content.userInfo["fcm_options"] as? [String: Any],
          let urlString = options["image"] as? String,
          let url = URL(string: urlString) else {
      contentHandler(request.content)
      return
    }

    URLSession.shared.downloadTask(with: url) { location, _, _ in
      if let location = location {
        let ext = url.pathExtension.isEmpty ? "jpg" : url.pathExtension
        let file = URL(fileURLWithPath: NSTemporaryDirectory())
          .appendingPathComponent("\(UUID().uuidString).\(ext)")
        try? FileManager.default.moveItem(at: location, to: file)
        if let attachment = try? UNNotificationAttachment(identifier: "image", url: file) {
          content.attachments = [attachment]
        }
      }
      contentHandler(content)
    }.resume()
  }

  override func serviceExtensionTimeWillExpire() {
    if let handler = contentHandler, let content = bestAttempt {
      handler(content)
    }
  }
}
