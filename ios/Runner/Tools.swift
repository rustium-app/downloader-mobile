import AVKit
import Flutter
import Speech
import UIKit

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

/// Just ask's voice on the iPhone: Apple's speech recogniser, on the phone only
/// (`requiresOnDeviceRecognition`), so nothing said leaves it. Where it cannot run on the
/// phone, voice is off and Just ask is typed. Commands are English words, as on the computer.
final class VoiceIOS: NSObject, FlutterStreamHandler {
  private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
  private let audio = AVAudioEngine()
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var task: SFSpeechRecognitionTask?
  private var sink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    sink = nil
    return nil
  }

  func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "available": result(available())
    case "listen": listen(result)
    case "stop":
      finish()
      result(nil)
    case "cancel":
      close()
      result(nil)
    default: result(FlutterMethodNotImplemented)
    }
  }

  private func available() -> Bool {
    guard let r = recognizer else { return false }
    return r.supportsOnDeviceRecognition
  }

  private func send(_ m: [String: Any]) {
    DispatchQueue.main.async { self.sink?(m) }
  }

  /// "ok" when listening, "permission" when speech or the microphone is not allowed, "off"
  /// with no on-device recogniser.
  private func listen(_ result: @escaping FlutterResult) {
    guard available() else { return result("off") }
    SFSpeechRecognizer.requestAuthorization { status in
      DispatchQueue.main.async {
        guard status == .authorized else { return result("permission") }
        AVAudioSession.sharedInstance().requestRecordPermission { ok in
          DispatchQueue.main.async {
            guard ok else { return result("permission") }
            do {
              try self.start()
              result("ok")
            } catch {
              self.close()
              result("off")
            }
          }
        }
      }
    }
  }

  private func start() throws {
    close()
    let session = AVAudioSession.sharedInstance()
    try session.setCategory(.record, mode: .measurement, options: .duckOthers)
    try session.setActive(true, options: .notifyOthersOnDeactivation)
    let req = SFSpeechAudioBufferRecognitionRequest()
    req.shouldReportPartialResults = true
    req.requiresOnDeviceRecognition = true
    request = req
    let input = audio.inputNode
    input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0)) { [weak self] buffer, _ in
      req.append(buffer)
      guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else { return }
      var sum: Float = 0
      for i in 0..<Int(buffer.frameLength) { sum += samples[i] * samples[i] }
      let rms = (sum / Float(buffer.frameLength)).squareRoot()
      self?.send(["type": "level", "value": Double(min(1, rms * 14))])
    }
    audio.prepare()
    try audio.start()
    send(["type": "ready"])
    task = recognizer?.recognitionTask(with: req) { [weak self] result, error in
      if let r = result {
        self?.send(["type": r.isFinal ? "final" : "partial", "text": r.bestTranscription.formattedString])
        if r.isFinal { DispatchQueue.main.async { self?.close() } }
      } else if error != nil {
        self?.send(["type": "error", "code": -1])
        DispatchQueue.main.async { self?.close() }
      }
    }
  }

  /// Stops listening; the recogniser then sends what it heard.
  private func finish() {
    if audio.isRunning {
      audio.stop()
      audio.inputNode.removeTap(onBus: 0)
    }
    request?.endAudio()
    send(["type": "end"])
  }

  func close() {
    if audio.isRunning {
      audio.stop()
      audio.inputNode.removeTap(onBus: 0)
    }
    request?.endAudio()
    task?.cancel()
    request = nil
    task = nil
    // Back to playing films and songs, as the app is set up at launch.
    try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}
