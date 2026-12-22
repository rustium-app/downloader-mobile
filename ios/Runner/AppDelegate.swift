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
  private var voice: VoiceIOS?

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
    let voice = VoiceIOS()
    self.voice = voice
    FlutterEventChannel(name: "rustium/voice/events", binaryMessenger: messenger).setStreamHandler(voice)
    FlutterMethodChannel(name: "rustium/voice", binaryMessenger: messenger).setMethodCallHandler { call, result in
      voice.handle(call, result)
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
    case "deviceModel":
      var info = utsname()
      uname(&info)
      let id = withUnsafeBytes(of: &info.machine) { String(decoding: $0.prefix(while: { $0 != 0 }), as: UTF8.self) }
      result(id)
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
    case "openWeb":
      if let s = args["url"] as? String, s.hasPrefix("https://"), let url = URL(string: s) { UIApplication.shared.open(url) }
      result(nil)
    case "notificationSettings":
      if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
      result(nil)
    case "notificationsAllowed": result(true)
    case "setNotifyDone":
      UserDefaults.standard.set(args["on"] as? Bool ?? true, forKey: "notifyDone")
      result(nil)
    case "doneWords":
      UserDefaults.standard.set(args["title"] as? String, forKey: "doneTitle")
      UserDefaults.standard.set(args["body"] as? String, forKey: "doneBody")
      result(nil)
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
