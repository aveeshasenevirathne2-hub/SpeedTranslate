import Foundation
import ScreenCaptureKit
import AVFoundation
import CoreMedia

@available(macOS 13.0, *)
class SystemAudioCapturer: NSObject, SCStreamOutput, SCStreamDelegate {
    private var stream: SCStream?
    private let targetAppName: String?
    private let audioQueue = DispatchQueue(label: "com.speedtranslate.audio", qos: .userInteractive)

    init(targetAppName: String? = nil) {
        self.targetAppName = targetAppName
        super.init()
    }

    func start() async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let display = content.displays.first else {
            throw NSError(domain: "AudioCapture", code: 1, userInfo: [NSLocalizedDescriptionKey: "No display found"])
        }

        var filter: SCContentFilter
        if let appName = targetAppName, !appName.isEmpty, appName != "All System Audio" {
            let matchingApps = content.applications.filter {
                $0.applicationName.localizedCaseInsensitiveContains(appName)
            }
            if !matchingApps.isEmpty {
                filter = SCContentFilter(display: display, including: matchingApps, exceptingWindows: [])
            } else {
                fputs("WARN: App '\(appName)' not found, capturing all system audio.\n", stderr)
                filter = SCContentFilter(display: display, excludingWindows: [])
            }
        } else {
            filter = SCContentFilter(display: display, excludingWindows: [])
        }

        let config = SCStreamConfiguration()
        config.capturesAudio = true
        config.sampleRate = 16000
        config.channelCount = 1
        config.excludesCurrentProcessAudio = true
        // Minimal video config required by SCStream
        config.width = 2
        config.height = 2
        config.minimumFrameInterval = CMTime(value: 1, timescale: 1)

        let stream = SCStream(filter: filter, configuration: config, delegate: self)
        try stream.addStreamOutput(self, type: .audio, sampleHandlerQueue: audioQueue)
        // Add a dummy screen output so ScreenCaptureKit doesn't complain on some macOS versions
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: audioQueue)
        try await stream.startCapture()
        self.stream = stream
        fputs("READY: Capturing 16kHz mono audio\n", stderr)
    }

    func stop() {
        stream?.stopCapture { _ in }
        stream = nil
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .audio, sampleBuffer.isValid else { return }
        guard let formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(formatDesc)?.pointee else {
            return
        }

        let numSamples = CMSampleBufferGetNumSamples(sampleBuffer)
        guard numSamples > 0 else { return }

        var blockBuffer: CMBlockBuffer?
        var audioBufferList = AudioBufferList(
            mNumberBuffers: 1,
            mBuffers: AudioBuffer(mNumberChannels: 1, mDataByteSize: 0, mData: nil)
        )

        let status = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
            sampleBuffer,
            bufferListSizeNeededOut: nil,
            bufferListOut: &audioBufferList,
            bufferListSize: MemoryLayout<AudioBufferList>.size,
            blockBufferAllocator: kCFAllocatorDefault,
            blockBufferMemoryAllocator: kCFAllocatorDefault,
            flags: kCMSampleBufferFlag_AudioBufferList_Assure16ByteAlignment,
            blockBufferOut: &blockBuffer
        )

        guard status == noErr, let dataPtr = audioBufferList.mBuffers.mData else { return }
        let byteSize = Int(audioBufferList.mBuffers.mDataByteSize)
        guard byteSize > 0 else { return }

        let isFloat = (asbd.mFormatFlags & kAudioFormatFlagIsFloat) != 0
        let channels = max(1, Int(asbd.mChannelsPerFrame))

        if isFloat && asbd.mBitsPerChannel == 32 && channels == 1 && Int(asbd.mSampleRate) == 16000 {
            let data = Data(bytes: dataPtr, count: byteSize)
            FileHandle.standardOutput.write(data)
        } else if isFloat && asbd.mBitsPerChannel == 32 {
            // Downmix to mono if needed
            let floatPtr = dataPtr.assumingMemoryBound(to: Float.self)
            let frameCount = byteSize / (MemoryLayout<Float>.size * channels)
            var mono = [Float](repeating: 0, count: frameCount)
            for i in 0..<frameCount {
                var sum: Float = 0
                for c in 0..<channels {
                    sum += floatPtr[i * channels + c]
                }
                mono[i] = sum / Float(channels)
            }
            mono.withUnsafeBytes { raw in
                FileHandle.standardOutput.write(Data(raw))
            }
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        fputs("ERROR: SCStream stopped: \(error.localizedDescription)\n", stderr)
        exit(1)
    }
}

@main
struct AudioCaptureCLI {
    static func main() async {
        let args = CommandLine.arguments
        if args.contains("--list-apps") {
            do {
                let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
                let names = Set(content.applications.map { $0.applicationName }.filter { !$0.isEmpty }).sorted()
                for name in names {
                    print(name)
                }
            } catch {
                fputs("ERROR: \(error.localizedDescription)\n", stderr)
                exit(1)
            }
            return
        }

        var targetApp: String? = nil
        if let idx = args.firstIndex(of: "--app"), idx + 1 < args.count {
            targetApp = args[idx + 1]
        }

        let capturer = SystemAudioCapturer(targetAppName: targetApp)
        do {
            try await capturer.start()
            // Keep running indefinitely
            while true {
                try await Task.sleep(nanoseconds: 1_000_000_000)
            }
        } catch {
            fputs("ERROR: Failed to start capture: \(error.localizedDescription)\n", stderr)
            exit(1)
        }
    }
}
