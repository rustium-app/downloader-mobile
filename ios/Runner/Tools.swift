import AVKit
import Flutter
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
