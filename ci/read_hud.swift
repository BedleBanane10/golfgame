import Foundation
import ImageIO
import Vision

let image = URL(fileURLWithPath: CommandLine.arguments[1])
// simctl screenshots can contain landscape content with portrait pixel orientation.
for orientation: CGImagePropertyOrientation in [.up, .right, .left, .down] {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = ["de-DE", "en-US"]
    try VNImageRequestHandler(url: image, orientation: orientation).perform([request])
    let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
    print(lines.joined(separator: "\n"))
    let text = lines.joined(separator: " ").lowercased()
    if text.contains("neuer run") || text.contains("neue hafenrunde") { break }
}
