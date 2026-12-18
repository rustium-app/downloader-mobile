import AVKit
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    _ = Downloads.shared
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "RustiumNative") {
      RustiumNative.shared.attach(registrar)
    }
  }

  /// iOS wakes the app when background downloads finish; hand over its completion handler.
  override func application(
    _ application: UIApplication,
    handleEventsForBackgroundURLSession identifier: String,
    completionHandler: @escaping () -> Void
  ) {
    Downloads.shared.backgroundDone = completionHandler
  }
}

/// The channels the Flutter screens use on the iPhone.
final class RustiumNative: NSObject, FlutterStreamHandler, FlutterSceneLifeCycleDelegate {
  static let shared = RustiumNative()
  private var linkSink: FlutterEventSink?
  private var pending: [String] = []
  private var jobs: JobEvents?
  private var speed: SpeedTestIOS?

  func attach(_ registrar: FlutterPluginRegistrar) {
    let messenger = registrar.messenger()
    // Links (rustium://pair, web links) reach the app through the scene.
    registrar.addSceneDelegate(self)
    FlutterMethodChannel(name: "rustium/native", binaryMessenger: messenger).setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }
    FlutterEventChannel(name: "rustium/links", binaryMessenger: messenger).setStreamHandler(self)
    let jobs = JobEvents()
    self.jobs = jobs
    FlutterEventChannel(name: "rustium/jobs/events", binaryMessenger: messenger).setStreamHandler(jobs)
    FlutterMethodChannel(name: "rustium/jobs", binaryMessenger: messenger).setMethodCallHandler { call, result in
      Downloads.shared.handle(call, result)
    }
    let speed = SpeedTestIOS()
    self.speed = speed
    FlutterEventChannel(name: "rustium/speed/events", binaryMessenger: messenger).setStreamHandler(speed)
    FlutterMethodChannel(name: "rustium/speed", binaryMessenger: messenger).setMethodCallHandler { call, result in
      speed.handle(call, result)
    }
  }

  func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions?) -> Bool {
    for ctx in connectionOptions?.urlContexts ?? [] { incoming(ctx.url.absoluteString) }
    return false
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
    for ctx in URLContexts { incoming(ctx.url.absoluteString) }
    return !URLContexts.isEmpty
  }

  func incoming(_ link: String) {
    if let sink = linkSink { sink(link) } else { pending.append(link) }
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    linkSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    linkSink = nil
    return nil
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "edition": result("ios")
    case "version": result(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.1.0")
    case "paths":
      result(["data": Downloads.shared.dataDir.path, "downloads": Downloads.shared.filesDir.path])
    case "deviceName": result(UIDevice.current.name)
    case "takeLinks":
      result(pending)
      pending.removeAll()
    case "open", "play":
      present(path: args["path"] as? String ?? "")
      result(true)
    case "share":
      share(path: args["path"] as? String ?? "")
      result(nil)
    case "thumbnail":
      result(Thumbs.of(path: args["path"] as? String ?? ""))
    case "shareImage":
      if let data = (args["png"] as? FlutterStandardTypedData)?.data {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(args["name"] as? String ?? "rustium.png")
        try? data.write(to: url)
        share(path: url.path)
      }
      result(nil)
    case "shareText":
      if let vc = top() {
        let sheet = UIActivityViewController(activityItems: [args["text"] as? String ?? ""], applicationActivities: nil)
        sheet.popoverPresentationController?.sourceView = vc.view
        vc.present(sheet, animated: true)
      }
      result(nil)
    case "notificationSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    case "notificationsAllowed": result(true)
    case "mobileData": result(["available": false, "on": false])
    default: result(nil)
    }
  }

  private func top() -> UIViewController? {
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    var vc = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController ?? scene?.windows.first?.rootViewController
    while let p = vc?.presentedViewController { vc = p }
    return vc
  }

  /// Videos and songs play in the system player, which has the AirPlay button; other files
  /// open in Quick Look.
  private func present(path: String) {
    let url = URL(fileURLWithPath: path)
    let media = ["mp4", "m4v", "mov", "mkv", "webm", "mp3", "m4a", "aac", "wav", "flac", "ogg", "opus"]
    if media.contains(url.pathExtension.lowercased()) {
      let vc = AVPlayerViewController()
      let player = AVPlayer(url: url)
      player.allowsExternalPlayback = true
      vc.player = player
      top()?.present(vc, animated: true) { player.play() }
    } else {
      let doc = UIDocumentInteractionController(url: url)
      doc.delegate = self
      doc.presentPreview(animated: true)
    }
  }

  private func share(path: String) {
    guard let vc = top() else { return }
    let sheet = UIActivityViewController(activityItems: [URL(fileURLWithPath: path)], applicationActivities: nil)
    sheet.popoverPresentationController?.sourceView = vc.view
    vc.present(sheet, animated: true)
  }
}

extension RustiumNative: UIDocumentInteractionControllerDelegate {
  func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
    top() ?? UIViewController()
  }
}

final class JobEvents: NSObject, FlutterStreamHandler {
  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    Downloads.shared.sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    Downloads.shared.sink = nil
    return nil
  }
}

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
  }

  var sink: FlutterEventSink?
  var backgroundDone: (() -> Void)?
  private var jobs: [String: Job] = [:]
  private var speeds: [String: (Int64, Date, Int64)] = [:]
  private let lock = NSLock()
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
    return id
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
            "error": j.error, "total": j.total, "done": j.done, "speed": speed, "eta": eta, "addedAt": j.addedAt, "resumable": true]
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

/// Small pictures of finished videos for the list.
enum Thumbs {
  static func of(path: String) -> String? {
    let url = URL(fileURLWithPath: path)
    let out = FileManager.default.temporaryDirectory.appendingPathComponent("thumb-\(abs(path.hashValue)).jpg")
    if FileManager.default.fileExists(atPath: out.path) { return out.path }
    let gen = AVAssetImageGenerator(asset: AVURLAsset(url: url))
    gen.appliesPreferredTrackTransform = true
    gen.maximumSize = CGSize(width: 192, height: 192)
    guard let cg = try? gen.copyCGImage(at: CMTime(seconds: 2, preferredTimescale: 600), actualTime: nil),
          let data = UIImage(cgImage: cg).jpegData(compressionQuality: 0.82) else { return nil }
    try? data.write(to: out)
    return out.path
  }
}

/// The speed test on iPhone: iOS picks the network, so this measures the connection in use
/// (Wi-Fi or mobile data) against Cloudflare's public speed test.
final class SpeedTestIOS: NSObject, FlutterStreamHandler, URLSessionDataDelegate {
  private var sink: FlutterEventSink?
  private var bytes: Int64 = 0
  private var stopped = false
  private let lock = NSLock()

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  private func emit(_ m: [String: Any]) { DispatchQueue.main.async { self.sink?(m) } }

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "networks": result([["id": "default", "name": "This connection", "kind": "wifi"]])
    case "start":
      stopped = false
      DispatchQueue.global().async { self.run(upload: (call.arguments as? [String: Any])?["upload"] as? Bool ?? true) }
      result(nil)
    case "stop":
      stopped = true
      result(nil)
    default: result(nil)
    }
  }

  private func run(upload: Bool) {
    let id = "default"
    // Ping: the best of four small requests after the first.
    var times: [Int] = []
    for _ in 0..<5 where !stopped {
      let t0 = Date()
      let sem = DispatchSemaphore(value: 0)
      URLSession.shared.dataTask(with: URL(string: "https://speed.cloudflare.com/__down?bytes=0")!) { _, _, _ in sem.signal() }.resume()
      _ = sem.wait(timeout: .now() + 6)
      times.append(Int(Date().timeIntervalSince(t0) * 1000))
    }
    emit(["phase": "ping", "network": id, "ping": (times.dropFirst().min() ?? times.first ?? 0)])
    measure(id: id, phase: "down", seconds: 8) { session in
      for _ in 0..<6 { session.dataTask(with: URL(string: "https://speed.cloudflare.com/__down?bytes=50000000")!).resume() }
    }
    if upload && !stopped {
      measure(id: id, phase: "up", seconds: 6) { session in
        let body = Data(count: 8 * 1024 * 1024)
        for _ in 0..<4 {
          var req = URLRequest(url: URL(string: "https://speed.cloudflare.com/__up")!)
          req.httpMethod = "POST"
          session.uploadTask(with: req, from: body).resume()
        }
      }
    }
    emit(["phase": "done"])
  }

  private func measure(id: String, phase: String, seconds: Double, start: (URLSession) -> Void) {
    lock.lock(); bytes = 0; lock.unlock()
    let session = URLSession(configuration: .ephemeral, delegate: self, delegateQueue: nil)
    start(session)
    let t0 = Date()
    var last: Int64 = 0, lastT = t0, smooth = 0.0
    var settled: (Int64, Date)? = nil
    while !stopped && Date().timeIntervalSince(t0) < seconds {
      Thread.sleep(forTimeInterval: 0.25)
      lock.lock(); let b = bytes; lock.unlock()
      let now = Date()
      let rate = Double(b - last) / now.timeIntervalSince(lastT)
      smooth = smooth == 0 ? rate : smooth * 0.6 + rate * 0.4
      last = b; lastT = now
      if settled == nil && now.timeIntervalSince(t0) > 1 { settled = (b, now) }
      emit(["phase": phase, "network": id, "bps": Int64(smooth)])
    }
    session.invalidateAndCancel()
    lock.lock(); let total = bytes; lock.unlock()
    let end = Date()
    let final: Double
    if let (b0, t1) = settled, end > t1 { final = Double(total - b0) / end.timeIntervalSince(t1) } else { final = Double(total) / end.timeIntervalSince(t0) }
    emit(["phase": phase, "network": id, "bps": Int64(final), "final": true])
  }

  func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
    lock.lock(); bytes += Int64(data.count); lock.unlock()
  }

  func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
    lock.lock(); bytes += bytesSent; lock.unlock()
  }
}
