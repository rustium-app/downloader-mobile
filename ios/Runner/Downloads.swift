import Flutter
import Network
import UIKit
import UserNotifications

/// Plain web downloads through a background URLSession: iOS keeps them going while the app is
/// closed and wakes it when they finish. No torrents and no video sites on the iPhone.
final class Downloads: NSObject, URLSessionDownloadDelegate {
  static let shared = Downloads()

  struct Job: Codable {
    var id: String
    var url: String
    var name: String
    var path: String
    var state: String
    var error: String?
    var total: Int64?
    var done: Int64
    var addedAt: Int64
    var task: Int?
    /// The network that carried it, as iOS reports it: wifi, cell or ethernet. Older entries have none.
    var network: String?
  }

  var sink: FlutterEventSink?
  var backgroundDone: (() -> Void)?
  private var jobs: [String: Job] = [:]
  private var speeds: [String: (Int64, Date, Int64)] = [:]
  private let lock = NSLock()
  /// Tells a wired iPad apart from Wi-Fi when a download that used no mobile data finishes.
  private let path: NWPathMonitor = {
    let m = NWPathMonitor()
    m.start(queue: DispatchQueue(label: "app.rustium.downloader.path"))
    return m
  }()
  private lazy var session: URLSession = {
    let c = URLSessionConfiguration.background(withIdentifier: "app.rustium.downloader.downloads")
    c.sessionSendsLaunchEvents = true
    c.isDiscretionary = false
    c.allowsCellularAccess = true
    return URLSession(configuration: c, delegate: self, delegateQueue: OperationQueue.main)
  }()

  /// Shown in the Files app under On My iPhone, Rustium Downloader.
  let filesDir: URL = {
    let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
    return d
  }()

  let dataDir: URL = {
    let d = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Rustium", isDirectory: true)
    try? FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
    return d
  }()

  private var listFile: URL { dataDir.appendingPathComponent("downloads.json") }
  private func resumeFile(_ id: String) -> URL { dataDir.appendingPathComponent("\(id).resume") }

  override init() {
    super.init()
    if let data = try? Data(contentsOf: listFile), let list = try? JSONDecoder().decode([Job].self, from: data) {
      for j in list { jobs[j.id] = j }
    }
    // Reconnect to tasks iOS kept running while the app was closed.
    session.getAllTasks { tasks in
      let live = Set(tasks.map { $0.taskIdentifier })
      for (id, j) in self.jobs where (j.state == "downloading" || j.state == "queued") && !(j.task.map(live.contains) ?? false) {
        self.jobs[id]?.state = "paused"
      }
      self.save()
    }
  }

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    let id = args["id"] as? String ?? ""
    switch call.method {
    case "list": result(jobs.values.map(map))
    case "add":
      guard let s = args["url"] as? String, let url = URL(string: s.trimmingCharacters(in: .whitespaces)),
            url.scheme == "https" || url.scheme == "http" else {
        result(FlutterError(code: "link", message: "Links start with https://", details: nil))
        return
      }
      result(add(url))
    case "pause": pause(id); result(nil)
    case "resume": resume(id); result(nil)
    case "remove": remove(id, deleteFile: args["deleteFile"] as? Bool ?? false); result(nil)
    case "videoInfo", "addVideo":
      result(FlutterError(code: "video", message: "Not on iPhone", details: nil))
    default: result(nil)
    }
  }

  private func add(_ url: URL) -> String {
    let id = String(UUID().uuidString.prefix(12))
    let name = url.lastPathComponent.isEmpty || url.lastPathComponent == "/" ? (url.host ?? "download") : url.lastPathComponent
    let task = session.downloadTask(with: url)
    task.taskDescription = id
    jobs[id] = Job(id: id, url: url.absoluteString, name: name.removingPercentEncoding ?? name, path: "", state: "downloading",
                   error: nil, total: nil, done: 0, addedAt: Int64(Date().timeIntervalSince1970), task: task.taskIdentifier)
    task.resume()
    emit(id)
    save()
    // Asks once, at the first download, whether a finished download may say so.
    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    return id
  }

  /// "Downloads finished", as on Android: once the last running download is done, when the app
  /// is not open in front, and only if the switch in Settings is on.
  private func tellDone() {
    let d = UserDefaults.standard
    guard d.object(forKey: "notifyDone") as? Bool ?? true, !jobs.values.contains(where: { $0.state == "downloading" }) else { return }
    let c = UNMutableNotificationContent()
    c.title = d.string(forKey: "doneTitle") ?? "Downloads finished"
    c.body = d.string(forKey: "doneBody") ?? "Tap to open them"
    c.sound = .default
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "rustium-done", content: c, trigger: nil))
  }

  private func pause(_ id: String) {
    guard let j = jobs[id], j.state == "downloading" || j.state == "queued" else { return }
    session.getAllTasks { tasks in
      guard let t = tasks.first(where: { $0.taskDescription == id }) as? URLSessionDownloadTask else { return }
      t.cancel { data in
        DispatchQueue.main.async {
          if let data { try? data.write(to: self.resumeFile(id)) }
          self.jobs[id]?.state = "paused"
          self.emit(id)
          self.save()
        }
      }
    }
  }

  private func resume(_ id: String) {
    guard let j = jobs[id], j.state == "paused" || j.state == "failed" else { return }
    let task: URLSessionDownloadTask
    if let data = try? Data(contentsOf: resumeFile(id)) {
      task = session.downloadTask(withResumeData: data)
      try? FileManager.default.removeItem(at: resumeFile(id))
    } else if let url = URL(string: j.url) {
      task = session.downloadTask(with: url)
    } else { return }
    task.taskDescription = id
    jobs[id]?.task = task.taskIdentifier
    jobs[id]?.state = "downloading"
    jobs[id]?.error = nil
    task.resume()
    emit(id)
    save()
  }

  private func remove(_ id: String, deleteFile: Bool) {
    guard let j = jobs.removeValue(forKey: id) else { return }
    session.getAllTasks { tasks in tasks.first(where: { $0.taskDescription == id })?.cancel() }
    try? FileManager.default.removeItem(at: resumeFile(id))
    if deleteFile, !j.path.isEmpty { try? FileManager.default.removeItem(atPath: j.path) }
    sink?(["id": id, "removed": true])
    save()
  }

  private func map(_ j: Job) -> [String: Any?] {
    let s = speeds[j.id]
    let speed = j.state == "downloading" ? (s?.2 ?? 0) : 0
    var eta: Int64? = nil
    if speed > 0, let t = j.total { eta = max(0, (t - j.done) / speed) }
    return ["id": j.id, "url": j.url, "name": j.name, "path": j.path, "kind": kind(j.name), "state": j.state,
            "error": j.error, "total": j.total, "done": j.done, "speed": speed, "eta": eta, "addedAt": j.addedAt, "resumable": true, "network": j.network]
  }

  private func kind(_ name: String) -> String {
    switch (name as NSString).pathExtension.lowercased() {
    case "mp4", "mkv", "mov", "m4v", "webm", "avi": return "video"
    case "mp3", "m4a", "aac", "flac", "wav", "ogg", "opus": return "music"
    case "pdf", "doc", "docx", "txt", "epub", "xls", "xlsx", "ppt", "pptx": return "document"
    case "zip", "rar", "7z", "tar", "gz", "xz": return "archive"
    case "jpg", "jpeg", "png", "heic", "gif", "webp": return "image"
    case "ipa", "dmg", "exe", "apk", "pkg": return "program"
    default: return "other"
    }
  }

  private func emit(_ id: String) {
    guard let j = jobs[id] else { return }
    sink?(map(j))
  }

  private func save() {
    if let data = try? JSONEncoder().encode(Array(jobs.values)) { try? data.write(to: listFile, options: .atomic) }
  }

  // URLSessionDownloadDelegate

  func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didWriteData bytesWritten: Int64,
                  totalBytesWritten: Int64, totalBytesExpectedToWrite: Int64) {
    guard let id = downloadTask.taskDescription, jobs[id] != nil else { return }
    jobs[id]?.done = totalBytesWritten
    jobs[id]?.total = totalBytesExpectedToWrite > 0 ? totalBytesExpectedToWrite : nil
    if let name = downloadTask.response?.suggestedFilename, jobs[id]?.path.isEmpty == true { jobs[id]?.name = name }
    let now = Date()
    let prev = speeds[id] ?? (totalBytesWritten, now, 0)
    let dt = now.timeIntervalSince(prev.1)
    if dt >= 0.5 {
      let rate = Int64(Double(totalBytesWritten - prev.0) / dt)
      speeds[id] = (totalBytesWritten, now, prev.2 == 0 ? rate : (prev.2 * 2 + rate) / 3)
      emit(id)
    } else if speeds[id] == nil {
      speeds[id] = prev
    }
  }

  func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
    guard let id = downloadTask.taskDescription, let j = jobs[id] else { return }
    let name = downloadTask.response?.suggestedFilename ?? j.name
    var dest = filesDir.appendingPathComponent(name)
    var n = 1
    while FileManager.default.fileExists(atPath: dest.path) {
      let base = (name as NSString).deletingPathExtension, ext = (name as NSString).pathExtension
      dest = filesDir.appendingPathComponent(ext.isEmpty ? "\(base) (\(n))" : "\(base) (\(n)).\(ext)")
      n += 1
    }
    do {
      try FileManager.default.moveItem(at: location, to: dest)
      jobs[id]?.path = dest.path
      jobs[id]?.name = dest.lastPathComponent
      jobs[id]?.state = "done"
      let size = (try? FileManager.default.attributesOfItem(atPath: dest.path)[.size] as? Int64) ?? j.done
      jobs[id]?.total = size
      jobs[id]?.done = size
    } catch {
      jobs[id]?.state = "failed"
      jobs[id]?.error = "Could not save the file"
    }
    emit(id)
    save()
    if jobs[id]?.state == "done" { tellDone() }
  }

  /// Which network carried the download, for the file's card. iOS says whether it used mobile
  /// data; otherwise it was Wi-Fi, or a cable on an iPad.
  func urlSession(_ session: URLSession, task: URLSessionTask, didFinishCollecting metrics: URLSessionTaskMetrics) {
    guard let id = task.taskDescription, jobs[id] != nil else { return }
    let fetched = metrics.transactionMetrics.filter { $0.resourceFetchType == .networkLoad }
    guard !fetched.isEmpty else { return }
    jobs[id]?.network = fetched.contains { $0.isCellular } ? "cell" : (path.currentPath.usesInterfaceType(.wiredEthernet) ? "ethernet" : "wifi")
    emit(id)
    save()
  }

  func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
    guard let id = task.taskDescription, let error = error as NSError?, jobs[id]?.state == "downloading" else { return }
    if error.code == NSURLErrorCancelled { return }
    if let data = error.userInfo[NSURLSessionDownloadTaskResumeData] as? Data { try? data.write(to: resumeFile(id)) }
    jobs[id]?.state = "failed"
    jobs[id]?.error = error.localizedDescription
    emit(id)
    save()
  }

  func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
    DispatchQueue.main.async {
      self.backgroundDone?()
      self.backgroundDone = nil
    }
  }
}
