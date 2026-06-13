import AVFoundation
import Foundation
import Observation

/// Wraps AVSpeechSynthesizer and republishes spoken ranges re-based onto the FULL
/// document text (the synthesizer reports ranges relative to the utterance string,
/// which may start mid-document when resuming).
@Observable
final class SpeechController {
    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private let delegateProxy = SpeechDelegateProxy()

    var isSpeaking = false
    var isPaused = false
    /// UTF-16 range in the full document currently being spoken.
    var currentRange: NSRange?

    /// 0.5×–2.0× display multiplier mapped onto AVSpeechUtterance rates.
    var rateMultiplier: Double {
        didSet { UserDefaults.standard.set(rateMultiplier, forKey: "speechRate") }
    }

    private var baseOffset = 0

    init() {
        let stored = UserDefaults.standard.double(forKey: "speechRate")
        rateMultiplier = stored == 0 ? 1.0 : stored
        delegateProxy.controller = self
        synthesizer.delegate = delegateProxy
    }

    private var utteranceRate: Float {
        // Default rate ≈ 0.5; clamp the multiplier into AVFoundation's valid band.
        let rate = AVSpeechUtteranceDefaultSpeechRate * Float(rateMultiplier)
        return min(max(rate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
    }

    /// Starts speaking `text` from a UTF-16 offset.
    func speak(text: String, from location: Int) {
        stop()
        let nsText = text as NSString
        guard nsText.length > 0 else { return }
        let start = min(max(location, 0), nsText.length - 1)
        baseOffset = start
        let utterance = AVSpeechUtterance(string: nsText.substring(from: start))
        utterance.rate = utteranceRate
        synthesizer.speak(utterance)
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .word)
    }

    func resume() {
        synthesizer.continueSpeaking()
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        isPaused = false
        currentRange = nil
    }

    // MARK: events forwarded from the delegate proxy

    fileprivate func handleWillSpeak(_ characterRange: NSRange) {
        currentRange = NSRange(
            location: baseOffset + characterRange.location,
            length: characterRange.length
        )
    }

    fileprivate func handleDidStart() {
        isSpeaking = true
        isPaused = false
    }

    fileprivate func handleDidPause() {
        isPaused = true
    }

    fileprivate func handleDidContinue() {
        isPaused = false
    }

    fileprivate func handleDidEnd() {
        isSpeaking = false
        isPaused = false
        currentRange = nil
    }
}

/// NSObject delegate kept separate from the @Observable controller so the ObjC
/// protocol conformance doesn't fight Swift 6 isolation checking. Callbacks may
/// arrive off the main actor; each hop is explicit.
private final class SpeechDelegateProxy: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    weak var controller: SpeechController?

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            self.controller?.handleWillSpeak(characterRange)
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.controller?.handleDidStart()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.controller?.handleDidPause()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.controller?.handleDidContinue()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.controller?.handleDidEnd()
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            self.controller?.handleDidEnd()
        }
    }
}
