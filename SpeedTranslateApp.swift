import Cocoa
import SwiftUI
import ScreenCaptureKit
import AVFoundation
import CoreMedia
import Combine

// MARK: - 100+ Languages Catalog

struct LanguageOption: Identifiable, Hashable {
    let code: String
    let name: String
    let nativeName: String
    var id: String { code }
}

enum LanguagesCatalog {
    static let all: [LanguageOption] = [
        LanguageOption(code: "auto", name: "Auto-Detect", nativeName: "Auto"),
        LanguageOption(code: "en", name: "English", nativeName: "English"),
        LanguageOption(code: "zh", name: "Chinese (Mandarin)", nativeName: "中文"),
        LanguageOption(code: "si", name: "Sinhala", nativeName: "සිංහල"),
        LanguageOption(code: "ta", name: "Tamil", nativeName: "தமிழ்"),
        LanguageOption(code: "hi", name: "Hindi", nativeName: "हिन्दी"),
        LanguageOption(code: "ja", name: "Japanese", nativeName: "日本語"),
        LanguageOption(code: "ko", name: "Korean", nativeName: "한국어"),
        LanguageOption(code: "es", name: "Spanish", nativeName: "Español"),
        LanguageOption(code: "fr", name: "French", nativeName: "Français"),
        LanguageOption(code: "de", name: "German", nativeName: "Deutsch"),
        LanguageOption(code: "ar", name: "Arabic", nativeName: "العربية"),
        LanguageOption(code: "ru", name: "Russian", nativeName: "Русский"),
        LanguageOption(code: "pt", name: "Portuguese", nativeName: "Português"),
        LanguageOption(code: "it", name: "Italian", nativeName: "Italiano"),
        LanguageOption(code: "th", name: "Thai", nativeName: "ไทย"),
        LanguageOption(code: "vi", name: "Vietnamese", nativeName: "Tiếng Việt"),
        LanguageOption(code: "id", name: "Indonesian", nativeName: "Bahasa Indonesia"),
        LanguageOption(code: "ms", name: "Malay", nativeName: "Bahasa Melayu"),
        LanguageOption(code: "tr", name: "Turkish", nativeName: "Türkçe"),
        LanguageOption(code: "nl", name: "Dutch", nativeName: "Nederlands"),
        LanguageOption(code: "pl", name: "Polish", nativeName: "Polski"),
        LanguageOption(code: "uk", name: "Ukrainian", nativeName: "Українська"),
        LanguageOption(code: "bn", name: "Bengali", nativeName: "বাংলা"),
        LanguageOption(code: "ur", name: "Urdu", nativeName: "اردو"),
        LanguageOption(code: "fa", name: "Persian", nativeName: "فارسی"),
        LanguageOption(code: "he", name: "Hebrew", nativeName: "עברית"),
        LanguageOption(code: "el", name: "Greek", nativeName: "Ελληνικά"),
        LanguageOption(code: "sv", name: "Swedish", nativeName: "Svenska"),
        LanguageOption(code: "da", name: "Danish", nativeName: "Dansk"),
        LanguageOption(code: "no", name: "Norwegian", nativeName: "Norsk"),
        LanguageOption(code: "fi", name: "Finnish", nativeName: "Suomi"),
        LanguageOption(code: "cs", name: "Czech", nativeName: "Čeština"),
        LanguageOption(code: "ro", name: "Romanian", nativeName: "Română"),
        LanguageOption(code: "hu", name: "Hungarian", nativeName: "Magyar"),
        LanguageOption(code: "sk", name: "Slovak", nativeName: "Slovenčina"),
        LanguageOption(code: "bg", name: "Bulgarian", nativeName: "Български"),
        LanguageOption(code: "hr", name: "Croatian", nativeName: "Hrvatski"),
        LanguageOption(code: "sr", name: "Serbian", nativeName: "Српски"),
        LanguageOption(code: "sl", name: "Slovenian", nativeName: "Slovenščina"),
        LanguageOption(code: "et", name: "Estonian", nativeName: "Eesti"),
        LanguageOption(code: "lv", name: "Latvian", nativeName: "Latviešu"),
        LanguageOption(code: "lt", name: "Lithuanian", nativeName: "Lietuvių"),
        LanguageOption(code: "tl", name: "Filipino / Tagalog", nativeName: "Tagalog"),
        LanguageOption(code: "sw", name: "Swahili", nativeName: "Kiswahili"),
        LanguageOption(code: "af", name: "Afrikaans", nativeName: "Afrikaans"),
        LanguageOption(code: "sq", name: "Albanian", nativeName: "Shqip"),
        LanguageOption(code: "am", name: "Amharic", nativeName: "አማርኛ"),
        LanguageOption(code: "hy", name: "Armenian", nativeName: "Հայերեն"),
        LanguageOption(code: "az", name: "Azerbaijani", nativeName: "Azərbaycan"),
        LanguageOption(code: "eu", name: "Basque", nativeName: "Euskara"),
        LanguageOption(code: "be", name: "Belarusian", nativeName: "Беларуская"),
        LanguageOption(code: "bs", name: "Bosnian", nativeName: "Bosanski"),
        LanguageOption(code: "ca", name: "Catalan", nativeName: "Català"),
        LanguageOption(code: "ceb", name: "Cebuano", nativeName: "Cebuano"),
        LanguageOption(code: "ny", name: "Chichewa", nativeName: "Chichewa"),
        LanguageOption(code: "co", name: "Corsican", nativeName: "Corsu"),
        LanguageOption(code: "eo", name: "Esperanto", nativeName: "Esperanto"),
        LanguageOption(code: "fy", name: "Frisian", nativeName: "Frysk"),
        LanguageOption(code: "gl", name: "Galician", nativeName: "Galego"),
        LanguageOption(code: "ka", name: "Georgian", nativeName: "ქართული"),
        LanguageOption(code: "gu", name: "Gujarati", nativeName: "ગુજરાતી"),
        LanguageOption(code: "ht", name: "Haitian Creole", nativeName: "Kreyòl"),
        LanguageOption(code: "ha", name: "Hausa", nativeName: "Hausa"),
        LanguageOption(code: "haw", name: "Hawaiian", nativeName: "ʻŌlelo Hawaiʻi"),
        LanguageOption(code: "hmn", name: "Hmong", nativeName: "Hmong"),
        LanguageOption(code: "is", name: "Icelandic", nativeName: "Íslenska"),
        LanguageOption(code: "ig", name: "Igbo", nativeName: "Igbo"),
        LanguageOption(code: "ga", name: "Irish", nativeName: "Gaeilge"),
        LanguageOption(code: "jv", name: "Javanese", nativeName: "Basa Jawa"),
        LanguageOption(code: "kn", name: "Kannada", nativeName: "ಕನ್ನಡ"),
        LanguageOption(code: "kk", name: "Kazakh", nativeName: "Қазақ"),
        LanguageOption(code: "km", name: "Khmer", nativeName: "ខ្មែរ"),
        LanguageOption(code: "ku", name: "Kurdish", nativeName: "Kurdî"),
        LanguageOption(code: "ky", name: "Kyrgyz", nativeName: "Кыргызча"),
        LanguageOption(code: "lo", name: "Lao", nativeName: "ລາວ"),
        LanguageOption(code: "la", name: "Latin", nativeName: "Latina"),
        LanguageOption(code: "lb", name: "Luxembourgish", nativeName: "Lëtzebuergesch"),
        LanguageOption(code: "mk", name: "Macedonian", nativeName: "Македонски"),
        LanguageOption(code: "mg", name: "Malagasy", nativeName: "Malagasy"),
        LanguageOption(code: "ml", name: "Malayalam", nativeName: "മലയാളം"),
        LanguageOption(code: "mt", name: "Maltese", nativeName: "Malti"),
        LanguageOption(code: "mi", name: "Maori", nativeName: "Māori"),
        LanguageOption(code: "mr", name: "Marathi", nativeName: "मराठी"),
        LanguageOption(code: "mn", name: "Mongolian", nativeName: "Монгол"),
        LanguageOption(code: "my", name: "Myanmar (Burmese)", nativeName: "မြန်မာ"),
        LanguageOption(code: "ne", name: "Nepali", nativeName: "नेपाली"),
        LanguageOption(code: "ps", name: "Pashto", nativeName: "پښتو"),
        LanguageOption(code: "pa", name: "Punjabi", nativeName: "ਪੰਜਾਬੀ"),
        LanguageOption(code: "sm", name: "Samoan", nativeName: "Gagana Samoa"),
        LanguageOption(code: "gd", name: "Scots Gaelic", nativeName: "Gàidhlig"),
        LanguageOption(code: "st", name: "Sesotho", nativeName: "Sesotho"),
        LanguageOption(code: "sn", name: "Shona", nativeName: "ChiShona"),
        LanguageOption(code: "sd", name: "Sindhi", nativeName: "سنڌي"),
        LanguageOption(code: "so", name: "Somali", nativeName: "Soomaali"),
        LanguageOption(code: "su", name: "Sundanese", nativeName: "Basa Sunda"),
        LanguageOption(code: "tg", name: "Tajik", nativeName: "Тоҷикӣ"),
        LanguageOption(code: "te", name: "Telugu", nativeName: "తెలుగు"),
        LanguageOption(code: "uz", name: "Uzbek", nativeName: "Oʻzbek"),
        LanguageOption(code: "cy", name: "Welsh", nativeName: "Cymraeg"),
        LanguageOption(code: "xh", name: "Xhosa", nativeName: "isiXhosa"),
        LanguageOption(code: "yi", name: "Yiddish", nativeName: "ייִדיש"),
        LanguageOption(code: "yo", name: "Yoruba", nativeName: "Yorùbá"),
        LanguageOption(code: "zu", name: "Zulu", nativeName: "isiZulu"),
        LanguageOption(code: "yue", name: "Cantonese", nativeName: "粵語"),
    ]

    static func name(for code: String) -> String {
        all.first(where: { $0.code == code })?.name ?? code.uppercased()
    }

    static func shortName(for code: String) -> String {
        switch code {
        case "auto": return "Auto"
        case "zh": return "Chinese"
        case "si": return "Sinhala"
        case "en": return "English"
        default: return name(for: code)
        }
    }
}

// MARK: - Presets & Models

enum FontSizePreset: String, CaseIterable {
    case small = "S"
    case medium = "M"
    case large = "L"

    var points: CGFloat {
        switch self {
        case .small: return 16
        case .medium: return 21
        case .large: return 27
        }
    }
}

enum SpeedPreset: String, CaseIterable {
    case ultraFast = "Ultra Fast (0.45s)"
    case balanced = "Balanced (0.60s)"
    case accurate = "Smooth (0.90s)"

    var interval: Double {
        switch self {
        case .ultraFast: return 0.45
        case .balanced: return 0.60
        case .accurate: return 0.90
        }
    }
}

enum ModelPreset: String, CaseIterable {
    case accurate = "Medium (Default ~0.45s)"
    case fast = "Small (Light ~0.5s)"
    case turbo = "Large-v3-Turbo (1.6GB)"

    var repo: String {
        switch self {
        case .accurate: return "mlx-community/whisper-medium-mlx"
        case .fast: return "mlx-community/whisper-small-mlx"
        case .turbo: return "mlx-community/whisper-large-v3-turbo"
        }
    }
}

struct TranscriptEntry: Identifiable, Equatable {
    let id = UUID()
    let time: String
    let lang: String
    let text: String
    let originalText: String
    let latencyMs: Int
}

final class TranslatorState: ObservableObject {
    @Published var isRunning: Bool = false
    @Published var isModelReady: Bool = false
    @Published var statusText: String = "Click Play to translate stream"
    @Published var previousEnglish: String = ""
    @Published var currentEnglish: String = ""
    @Published var currentOriginal: String = ""
    @Published var detectedLang: String = ""
    @Published var lastLatencyMs: Int = 0
    @Published var audioLevel: Float = 0.0

    @Published var history: [TranscriptEntry] = []
    @Published var showHistory: Bool = false
    @Published var showSubtitles: Bool = true
    @Published var showOriginalSubline: Bool = false
    @Published var showOverlay: Bool = true
    @Published var showLatencyBadge: Bool = true
    @Published var isLocked: Bool = false
    @Published var ttsEnabled: Bool = false
    @Published var autoSaveEnabled: Bool = true
    @Published var copiedToast: Bool = false
    @Published var fontSize: FontSizePreset = .medium
    @Published var sourceLang: String = "auto"
    @Published var targetLang: String = "en"
    @Published var speedPreset: SpeedPreset = .balanced
    @Published var modelPreset: ModelPreset = .accurate
    @Published var selectedApp: String = "All System Audio"
    @Published var availableApps: [String] = ["All System Audio"]

    @Published var showSettings: Bool = false
    @Published var showFromPicker: Bool = false
    @Published var showToPicker: Bool = false
    @Published var showAbout: Bool = false

    @Published var installedModels: Set<String> = []
    @Published var installedLangPacks: Set<String> = []
    @Published var downloadStatus: String = ""
    @Published var isDownloading: Bool = false
}

// MARK: - Unix Socket Client

final class UnixAudioSocketClient {
    private var fd: Int32 = -1
    private let queue = DispatchQueue(label: "com.speedtranslate.socket", qos: .userInteractive)

    func connect(path: String) -> Bool {
        fd = socket(AF_UNIX, SOCK_STREAM, 0)
        guard fd >= 0 else { return false }

        var addr = sockaddr_un()
        addr.sun_family = sa_family_t(AF_UNIX)
        let maxLen = MemoryLayout.size(ofValue: addr.sun_path)
        let bytes = Array(path.utf8)
        guard bytes.count < maxLen else {
            close(fd)
            fd = -1
            return false
        }
        withUnsafeMutablePointer(to: &addr.sun_path) { ptr in
            ptr.withMemoryRebound(to: UInt8.self, capacity: maxLen) { buf in
                for i in 0..<bytes.count { buf[i] = bytes[i] }
                buf[bytes.count] = 0
            }
        }

        let len = socklen_t(MemoryLayout<sockaddr_un>.size)
        let res = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                Darwin.connect(fd, $0, len)
            }
        }
        if res != 0 {
            close(fd)
            fd = -1
            return false
        }
        return true
    }

    func send(_ data: Data) {
        guard fd >= 0 else { return }
        queue.async { [weak self] in
            guard let self = self, self.fd >= 0 else { return }
            data.withUnsafeBytes { raw in
                guard let base = raw.baseAddress else { return }
                var sent = 0
                while sent < data.count {
                    let n = Darwin.send(self.fd, base.advanced(by: sent), data.count - sent, 0)
                    if n <= 0 { break }
                    sent += n
                }
            }
        }
    }

    func disconnect() {
        queue.sync {
            if fd >= 0 {
                close(fd)
                fd = -1
            }
        }
    }
}

// MARK: - ScreenCaptureKit Audio Capturer

@available(macOS 13.0, *)
final class StreamAudioCapturer: NSObject, SCStreamOutput, SCStreamDelegate {
    private var stream: SCStream?
    private let audioQueue = DispatchQueue(label: "com.speedtranslate.scaudio", qos: .userInteractive)
    private let onAudioData: (Data) -> Void
    private let onError: (String) -> Void

    init(onAudioData: @escaping (Data) -> Void, onError: @escaping (String) -> Void) {
        self.onAudioData = onAudioData
        self.onError = onError
        super.init()
    }

    static func fetchApps() async -> [String] {
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
            let names = Set(content.applications.map { $0.applicationName }.filter { !$0.isEmpty }).sorted()
            return ["All System Audio"] + names
        } catch {
            return ["All System Audio"]
        }
    }

    func start(targetAppName: String) async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let display = content.displays.first else {
            throw NSError(domain: "SpeedTranslate", code: 1, userInfo: [NSLocalizedDescriptionKey: "No display found"])
        }

        let filter: SCContentFilter
        if targetAppName != "All System Audio" && !targetAppName.isEmpty {
            let matching = content.applications.filter {
                $0.applicationName.localizedCaseInsensitiveContains(targetAppName)
            }
            if !matching.isEmpty {
                filter = SCContentFilter(display: display, including: matching, exceptingWindows: [])
            } else {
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
        config.width = 2
        config.height = 2
        config.minimumFrameInterval = CMTime(value: 1, timescale: 1)

        let stream = SCStream(filter: filter, configuration: config, delegate: self)
        try stream.addStreamOutput(self, type: .audio, sampleHandlerQueue: audioQueue)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: audioQueue)
        try await stream.startCapture()
        self.stream = stream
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
        guard CMSampleBufferGetNumSamples(sampleBuffer) > 0 else { return }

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

        if isFloat && asbd.mBitsPerChannel == 32 && channels == 1 {
            onAudioData(Data(bytes: dataPtr, count: byteSize))
        } else if isFloat && asbd.mBitsPerChannel == 32 {
            let floatPtr = dataPtr.assumingMemoryBound(to: Float.self)
            let frameCount = byteSize / (MemoryLayout<Float>.size * channels)
            var mono = [Float](repeating: 0, count: frameCount)
            for i in 0..<frameCount {
                var sum: Float = 0
                for c in 0..<channels { sum += floatPtr[i * channels + c] }
                mono[i] = sum / Float(channels)
            }
            mono.withUnsafeBytes { raw in onAudioData(Data(raw)) }
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        onError(error.localizedDescription)
    }
}

// MARK: - Translation Controller

@MainActor
final class TranslationController {
    let state = TranslatorState()
    weak var panel: FloatingPanel?
    var onStatusChange: (() -> Void)?

    private var process: Process?
    private var stdinPipe: Pipe?
    private var socketClient: UnixAudioSocketClient?
    private var capturer: StreamAudioCapturer?
    private let synthesizer = AVSpeechSynthesizer()
    private var lastSpokenText = ""
    private var socketPath = ""
    private var sessionLogURL: URL?

    private let timeFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "HH:mm:ss"
        return df
    }()

    private let fileFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "yyyy-MM-dd_HH-mm"
        return df
    }()

    private var projectDir: String {
        let bundleParent = Bundle.main.bundleURL.deletingLastPathComponent().path
        let localEngine = (bundleParent as NSString).appendingPathComponent("translator_engine.py")
        if FileManager.default.fileExists(atPath: localEngine) {
            return bundleParent
        }
        return "/Users/aveeshasenevirathne/Documents/BEamng test/SpeedTranslate"
    }

    var savedTranscriptsDir: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("SpeedTranslate", isDirectory: true)
    }

    func openSavedFolder() {
        try? FileManager.default.createDirectory(at: savedTranscriptsDir, withIntermediateDirectories: true)
        NSWorkspace.shared.open(savedTranscriptsDir)
    }

    private func appendLineToSaveFile(_ entry: TranscriptEntry) {
        guard state.autoSaveEnabled else { return }
        try? FileManager.default.createDirectory(at: savedTranscriptsDir, withIntermediateDirectories: true)
        if sessionLogURL == nil {
            let name = "Transcript_\(fileFormatter.string(from: Date())).txt"
            sessionLogURL = savedTranscriptsDir.appendingPathComponent(name)
        }
        guard let url = sessionLogURL else { return }
        let line = "[\(entry.time)] (\(entry.lang)) \(entry.text)\n"
        if let data = line.data(using: .utf8) {
            if FileManager.default.fileExists(atPath: url.path),
               let handle = try? FileHandle(forWritingTo: url) {
                handle.seekToEndOfFile()
                handle.write(data)
                try? handle.close()
            } else {
                try? data.write(to: url)
            }
        }
    }

    func refreshApps() {
        Task {
            let apps = await StreamAudioCapturer.fetchApps()
            self.state.availableApps = apps
        }
    }

    func refreshDownloadsStatus() {
        let dir = projectDir
        let pythonPath = (dir as NSString).appendingPathComponent(".venv/bin/python")
        let mgrPath = (dir as NSString).appendingPathComponent("language_manager.py")

        DispatchQueue.global(qos: .utility).async {
            let proc = Process()
            proc.executableURL = URL(fileURLWithPath: pythonPath)
            proc.arguments = [mgrPath, "status"]
            let pipe = Pipe()
            proc.standardOutput = pipe
            try? proc.run()
            proc.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                let models = Set(obj["whisper_models"] as? [String] ?? [])
                let langs = Set(obj["argos_langs"] as? [String] ?? [])
                Task { @MainActor [weak self] in
                    self?.state.installedModels = models
                    self?.state.installedLangPacks = langs
                }
            }
        }
    }

    func downloadLanguagePack(_ code: String) {
        guard !state.isDownloading else { return }
        state.isDownloading = true
        state.downloadStatus = "Preparing \(LanguagesCatalog.name(for: code))..."
        runManagerTask(args: ["download-lang", "--target", code])
    }

    func downloadModel(_ repo: String) {
        guard !state.isDownloading else { return }
        state.isDownloading = true
        state.downloadStatus = "Downloading \(repo.split(separator: "/").last ?? "")..."
        runManagerTask(args: ["download-model", "--target", repo])
    }

    private func runManagerTask(args: [String]) {
        let dir = projectDir
        let pythonPath = (dir as NSString).appendingPathComponent(".venv/bin/python")
        let mgrPath = (dir as NSString).appendingPathComponent("language_manager.py")

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: pythonPath)
        proc.arguments = [mgrPath] + args
        let outPipe = Pipe()
        proc.standardOutput = outPipe

        outPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty, let str = String(data: data, encoding: .utf8) else { return }
            for line in str.components(separatedBy: .newlines) where !line.isEmpty {
                if let jsonData = line.data(using: .utf8),
                   let obj = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                    let msg = obj["message"] as? String ?? ""
                    let status = obj["status"] as? String ?? ""
                    Task { @MainActor [weak self] in
                        self?.state.downloadStatus = msg
                        if status == "done" || status == "error" {
                            self?.state.isDownloading = false
                            self?.refreshDownloadsStatus()
                        }
                    }
                }
            }
        }
        proc.terminationHandler = { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.state.isDownloading = false
                self?.refreshDownloadsStatus()
            }
        }
        try? proc.run()
    }

    func toggle() {
        if state.isRunning { stop() } else { start() }
    }

    func toggleOverlay() {
        state.showOverlay.toggle()
        if state.showOverlay { panel?.orderFrontRegardless() } else { panel?.orderOut(nil) }
        onStatusChange?()
    }

    func toggleLock() {
        state.isLocked.toggle()
        panel?.isMovableByWindowBackground = !state.isLocked
        onStatusChange?()
    }

    func centerOverlay() {
        guard let panel = panel else { return }
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let x = screen.visibleFrame.midX - panel.frame.width / 2
        let y = screen.visibleFrame.minY + 40
        panel.setFrameOrigin(NSPoint(x: x, y: y))
    }

    func copyLatest() {
        let text = !state.currentEnglish.isEmpty ? state.currentEnglish : state.previousEnglish
        guard !text.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        state.copiedToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.state.copiedToast = false
        }
    }

    func copyAllHistory() {
        let joined = state.history.map { "[\($0.time)] \($0.text)" }.joined(separator: "\n")
        guard !joined.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(joined, forType: .string)
        state.copiedToast = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.state.copiedToast = false
        }
    }

    func start() {
        guard !state.isRunning else { return }
        state.isRunning = true
        state.isModelReady = false
        state.statusText = "Starting MLX Whisper on Apple M5..."
        state.previousEnglish = ""
        state.currentEnglish = ""
        state.currentOriginal = ""
        state.audioLevel = 0
        sessionLogURL = nil
        onStatusChange?()

        let dir = projectDir
        let pythonPath = (dir as NSString).appendingPathComponent(".venv/bin/python")
        let enginePath = (dir as NSString).appendingPathComponent("translator_engine.py")
        socketPath = "/tmp/speedtranslate_\(ProcessInfo.processInfo.processIdentifier).sock"

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: pythonPath)
        proc.arguments = [
            enginePath,
            "--model", state.modelPreset.repo,
            "--source", state.sourceLang,
            "--target", state.targetLang,
            "--audio-socket", socketPath,
        ]
        proc.currentDirectoryURL = URL(fileURLWithPath: dir)

        let outPipe = Pipe()
        let errPipe = Pipe()
        let inPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError = errPipe
        proc.standardInput = inPipe
        self.stdinPipe = inPipe
        self.process = proc

        outPipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty, let str = String(data: data, encoding: .utf8) else { return }
            for line in str.components(separatedBy: .newlines) where !line.isEmpty {
                if let jsonData = line.data(using: .utf8),
                   let obj = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                    Task { @MainActor [weak self] in
                        self?.handleEngineEvent(obj)
                    }
                }
            }
        }

        errPipe.fileHandleForReading.readabilityHandler = { handle in _ = handle.availableData }

        proc.terminationHandler = { [weak self] _ in
            Task { @MainActor [weak self] in
                if self?.state.isRunning == true { self?.stop() }
            }
        }

        do {
            try proc.run()
        } catch {
            state.statusText = "Failed to launch engine: \(error.localizedDescription)"
            state.isRunning = false
            onStatusChange?()
        }
    }

    private func handleEngineEvent(_ obj: [String: Any]) {
        guard let type = obj["type"] as? String else { return }
        if type == "level" {
            let rms = obj["rms"] as? Double ?? 0.0
            state.audioLevel = Float(min(1.0, max(0.0, rms * 10.0)))
        } else if type == "status" {
            let status = obj["status"] as? String ?? ""
            let msg = obj["message"] as? String ?? ""
            if status == "loading" {
                state.statusText = msg
            } else if status == "ready" {
                state.isModelReady = true
                state.statusText = "Listening to stream..."
                onStatusChange?()
            } else if status == "socket_ready" {
                connectAudioCapture()
            } else if status == "error" {
                state.statusText = "Error: \(msg)"
            }
        } else if type == "caption" {
            let en = obj["en"] as? String ?? ""
            let src = obj["src"] as? String ?? ""
            let lang = obj["lang"] as? String ?? ""
            let isFinal = obj["is_final"] as? Bool ?? false
            let latencyMs = obj["latency_ms"] as? Int ?? 0

            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                if isFinal {
                    if !en.isEmpty {
                        state.previousEnglish = en
                        let entry = TranscriptEntry(
                            time: timeFormatter.string(from: Date()),
                            lang: lang.uppercased(),
                            text: en,
                            originalText: src,
                            latencyMs: latencyMs
                        )
                        state.history.append(entry)
                        if state.history.count > 80 {
                            state.history.removeFirst(state.history.count - 80)
                        }
                        appendLineToSaveFile(entry)
                    }
                    state.currentEnglish = ""
                    state.currentOriginal = ""
                } else {
                    state.currentEnglish = en
                    state.currentOriginal = src
                }
            }
            state.detectedLang = lang
            state.lastLatencyMs = latencyMs
            state.statusText = ""

            if isFinal && state.ttsEnabled && !en.isEmpty && en != lastSpokenText {
                lastSpokenText = en
                speak(en)
            }
        }
    }

    private func connectAudioCapture() {
        let client = UnixAudioSocketClient()
        guard client.connect(path: socketPath) else {
            state.statusText = "Failed to connect audio stream"
            return
        }
        self.socketClient = client

        let cap = StreamAudioCapturer(
            onAudioData: { [weak client] data in client?.send(data) },
            onError: { [weak self] errMsg in
                Task { @MainActor [weak self] in
                    self?.state.statusText = "Audio error: \(errMsg)"
                }
            }
        )
        self.capturer = cap

        Task {
            do {
                try await cap.start(targetAppName: state.selectedApp)
            } catch {
                self.state.statusText = "Grant Screen & Audio Recording permission in System Settings"
                self.stop()
            }
        }
    }

    func sendConfig() {
        guard let pipe = stdinPipe, state.isRunning else { return }
        let payload: [String: Any] = [
            "cmd": "set_config",
            "source_lang": state.sourceLang,
            "target_lang": state.targetLang,
            "update_interval": state.speedPreset.interval,
        ]
        if let data = try? JSONSerialization.data(withJSONObject: payload),
           var str = String(data: data, encoding: .utf8) {
            str += "\n"
            if let out = str.data(using: .utf8) {
                pipe.fileHandleForWriting.write(out)
            }
        }
        onStatusChange?()
    }

    func switchApp(_ appName: String) {
        state.selectedApp = appName
        if state.isRunning {
            capturer?.stop()
            let cap = StreamAudioCapturer(
                onAudioData: { [weak self] data in self?.socketClient?.send(data) },
                onError: { [weak self] errMsg in
                    Task { @MainActor [weak self] in self?.state.statusText = "Audio error: \(errMsg)" }
                }
            )
            self.capturer = cap
            Task { try? await cap.start(targetAppName: appName) }
        }
    }

    func speak(_ text: String) {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: state.targetLang == "en" ? "en-US" : state.targetLang)
        utterance.rate = 0.56
        synthesizer.speak(utterance)
    }

    func stop() {
        capturer?.stop()
        capturer = nil
        socketClient?.disconnect()
        socketClient = nil
        if let pipe = stdinPipe {
            let quitData = "{\"cmd\":\"quit\"}\n".data(using: .utf8)!
            pipe.fileHandleForWriting.write(quitData)
        }
        process?.terminate()
        process = nil
        stdinPipe = nil
        state.isRunning = false
        state.isModelReady = false
        state.audioLevel = 0
        state.statusText = "Stopped — click Play to translate"
        onStatusChange?()
    }
}

// MARK: - Searchable Language Picker & Download Manager Popover

struct LanguagePickerPopover: View {
    @ObservedObject var state: TranslatorState
    let controller: TranslationController
    let isSource: Bool
    @State private var query = ""

    var filtered: [LanguageOption] {
        let base = isSource ? LanguagesCatalog.all : LanguagesCatalog.all.filter { $0.code != "auto" }
        if query.trimmingCharacters(in: .whitespaces).isEmpty { return base }
        let q = query.lowercased()
        return base.filter {
            $0.name.lowercased().contains(q) ||
            $0.nativeName.lowercased().contains(q) ||
            $0.code.lowercased().contains(q)
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Text(isSource ? "Translate From (100+ Languages)" : "Translate To (100+ Languages)")
                    .font(.headline)
                Spacer()
            }

            TextField("Search Sinhala, Chinese, Japanese...", text: $query)
                .textFieldStyle(.roundedBorder)

            if !state.downloadStatus.isEmpty {
                HStack(spacing: 6) {
                    if state.isDownloading {
                        ProgressView().scaleEffect(0.6)
                    }
                    Text(state.downloadStatus)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    Spacer()
                }
            }

            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(filtered) { lang in
                        let isSelected = (isSource ? state.sourceLang : state.targetLang) == lang.code
                        let isOfflineInstalled = lang.code == "auto" || lang.code == "en" || state.installedLangPacks.contains(lang.code)

                        HStack {
                            Button(action: {
                                if isSource {
                                    state.sourceLang = lang.code
                                    state.showFromPicker = false
                                } else {
                                    state.targetLang = lang.code
                                    state.showToPicker = false
                                }
                                controller.sendConfig()
                            }) {
                                HStack {
                                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(isSelected ? .green : .secondary)
                                    Text(lang.name)
                                        .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                                    Spacer()
                                    Text(lang.nativeName)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if lang.code != "auto" && lang.code != "en" {
                                Button(action: {
                                    controller.downloadLanguagePack(lang.code)
                                }) {
                                    Image(systemName: isOfflineInstalled ? "checkmark.icloud.fill" : "arrow.down.circle")
                                        .foregroundColor(isOfflineInstalled ? .green : .accentColor)
                                        .font(.system(size: 13))
                                }
                                .buttonStyle(.plain)
                                .help(isOfflineInstalled ? "Offline pack installed" : "Download offline language pack")
                                .disabled(state.isDownloading)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
                        .cornerRadius(6)
                    }
                }
            }
            .frame(height: 250)
        }
        .padding(14)
        .frame(width: 320)
        .onAppear { controller.refreshDownloadsStatus() }
    }
}

// MARK: - Live Audio Waveform & Animated Pulse

struct AudioWaveformView: View {
    let level: Float
    let isRunning: Bool

    var body: some View {
        HStack(spacing: 2.5) {
            ForEach(0..<4, id: \.self) { idx in
                let scale = isRunning ? max(0.22, min(1.0, CGFloat(level) * (idx % 2 == 0 ? 1.2 : 0.85))) : 0.2
                Capsule()
                    .fill(isRunning ? Color.green.opacity(0.95) : Color.white.opacity(0.3))
                    .frame(width: 2.5, height: 4 + 13 * scale)
                    .animation(.spring(response: 0.15, dampingFraction: 0.6), value: level)
            }
        }
        .frame(width: 18, height: 18)
    }
}

// MARK: - Window Drag Helper

struct WindowDragHandle: NSViewRepresentable {
    let isLocked: Bool

    func makeNSView(context: Context) -> NSView {
        let view = DraggableNSView()
        view.isLocked = isLocked
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        (nsView as? DraggableNSView)?.isLocked = isLocked
    }

    final class DraggableNSView: NSView {
        var isLocked = false
        override var mouseDownCanMoveWindow: Bool { !isLocked }
        override func mouseDown(with event: NSEvent) {
            if !isLocked {
                window?.performDrag(with: event)
            }
        }
    }
}

// MARK: - Floating Liquid Glass Overlay View

struct OverlayView: View {
    @ObservedObject var state: TranslatorState
    let controller: TranslationController
    @State private var pulseRing = false

    var body: some View {
        GlassEffectContainer(spacing: 12) {
            VStack(spacing: 10) {
                Spacer(minLength: 0)

                // 1. Live Transcript History Drawer
                if state.showHistory {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Label("Live Saved Transcript", systemImage: "text.bubble.fill")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white.opacity(0.92))
                            Spacer()
                            Button("Open Folder") { controller.openSavedFolder() }
                                .font(.system(size: 11, weight: .medium))
                                .buttonStyle(.plain)
                                .foregroundColor(.cyan)
                            Button("Copy All") { controller.copyAllHistory() }
                                .font(.system(size: 11, weight: .medium))
                                .buttonStyle(.plain)
                                .foregroundColor(.white.opacity(0.9))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.white.opacity(0.15))
                                .clipShape(Capsule())
                            Button("Clear") { state.history.removeAll() }
                                .font(.system(size: 11, weight: .medium))
                                .buttonStyle(.plain)
                                .foregroundColor(.white.opacity(0.65))
                        }

                        if state.history.isEmpty {
                            Text("Translated sentences auto-save to Documents/SpeedTranslate...")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.55))
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 10)
                        } else {
                            ScrollViewReader { proxy in
                                ScrollView {
                                    LazyVStack(alignment: .leading, spacing: 6) {
                                        ForEach(state.history) { entry in
                                            HStack(alignment: .top, spacing: 8) {
                                                Text(entry.time)
                                                    .font(.system(size: 10, design: .monospaced))
                                                    .foregroundColor(.white.opacity(0.45))
                                                Text(entry.text)
                                                    .font(.system(size: 12.5))
                                                    .foregroundColor(.white.opacity(0.95))
                                                    .textSelection(.enabled)
                                                Spacer(minLength: 4)
                                                Button(action: { controller.speak(entry.text) }) {
                                                    Image(systemName: "speaker.wave.1")
                                                        .font(.system(size: 10))
                                                        .foregroundColor(.white.opacity(0.5))
                                                }
                                                .buttonStyle(.plain)
                                            }
                                            .id(entry.id)
                                        }
                                    }
                                }
                                .frame(height: 120)
                                .onChange(of: state.history.count) { _, _ in
                                    if let last = state.history.last {
                                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                                    }
                                }
                            }
                        }
                    }
                    .padding(14)
                    .frame(width: 580)
                    .glassEffect(.regular.tint(.black.opacity(0.32)), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // 2. Clean Liquid Glass Subtitle Pill (NO black rectangular corners!)
                if state.showSubtitles {
                    VStack(spacing: 5) {
                        if !state.currentEnglish.isEmpty || !state.previousEnglish.isEmpty {
                            if !state.previousEnglish.isEmpty {
                                Text(state.previousEnglish)
                                    .font(.system(size: max(13, state.fontSize.points - 4), weight: .regular, design: .rounded))
                                    .foregroundColor(.white.opacity(0.70))
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .fixedSize(horizontal: false, vertical: true)
                            }

                            if !state.currentEnglish.isEmpty {
                                Text(state.currentEnglish)
                                    .font(.system(size: state.fontSize.points, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(3)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .shadow(color: .black.opacity(0.5), radius: 2, x: 0, y: 1)
                            }

                            if state.showOriginalSubline && !state.currentOriginal.isEmpty {
                                Text(state.currentOriginal)
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(.yellow.opacity(0.85))
                                    .lineLimit(1)
                            }

                            if state.showLatencyBadge && (state.lastLatencyMs > 0 || state.copiedToast) {
                                HStack(spacing: 6) {
                                    if state.copiedToast {
                                        Text("Copied to clipboard!")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundColor(.green)
                                    } else {
                                        if !state.detectedLang.isEmpty {
                                            Text("\(state.detectedLang.uppercased()) → \(state.targetLang.uppercased())")
                                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                                .foregroundColor(.white.opacity(0.58))
                                        }
                                        Text("• \(state.lastLatencyMs)ms")
                                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                                            .foregroundColor(.green.opacity(0.95))
                                        if state.autoSaveEnabled {
                                            Text("• SAVED")
                                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                                .foregroundColor(.cyan.opacity(0.85))
                                        }
                                    }
                                }
                            }
                        } else {
                            Text(state.statusText)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.86))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, 26)
                    .padding(.vertical, 14)
                    .frame(minWidth: 340, maxWidth: 760)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(WindowDragHandle(isLocked: state.isLocked))
                    .glassEffect(.regular.tint(.black.opacity(0.32)), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .onTapGesture(count: 2) {
                        controller.copyLatest()
                    }
                    .transition(.scale(scale: 0.96).combined(with: .opacity))
                }

                // 3. Liquid Glass Floating Control Capsule
                HStack(spacing: 10) {
                    // Start / Stop Button with pulsing live ring
                    Button(action: { controller.toggle() }) {
                        ZStack {
                            if state.isRunning {
                                Circle()
                                    .stroke(Color.red.opacity(0.6), lineWidth: 2)
                                    .frame(width: 30, height: 30)
                                    .scaleEffect(pulseRing ? 1.28 : 1.0)
                                    .opacity(pulseRing ? 0.0 : 0.9)
                                    .animation(.easeOut(duration: 1.1).repeatForever(autoreverses: false), value: pulseRing)
                            }
                            Circle()
                                .fill(state.isRunning ? Color.red.opacity(0.88) : Color.green.opacity(0.88))
                                .frame(width: 28, height: 28)
                            if state.isRunning {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.white)
                                    .frame(width: 10, height: 10)
                            } else {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .onChange(of: state.isRunning) { _, running in
                        pulseRing = running
                    }
                    .help(state.isRunning ? "Stop Translation" : "Start Live Translation")

                    AudioWaveformView(level: state.audioLevel, isRunning: state.isRunning)
                        .help("Live stream audio level")

                    Button(action: { state.ttsEnabled.toggle(); controller.onStatusChange?() }) {
                        Image(systemName: state.ttsEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 13))
                            .foregroundColor(state.ttsEnabled ? .green : .white.opacity(0.82))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .help("Toggle Voice Dubbing (TTS)")

                    Button(action: { withAnimation(.spring()) { state.showSubtitles.toggle() } }) {
                        Image(systemName: state.showSubtitles ? "captions.bubble.fill" : "captions.bubble")
                            .font(.system(size: 13))
                            .foregroundColor(state.showSubtitles ? .white : .white.opacity(0.5))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .help("Show / Hide Subtitles")

                    Button(action: { withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { state.showHistory.toggle() } }) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 13))
                            .foregroundColor(state.showHistory ? .cyan : .white.opacity(0.82))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .help("Live Saved Transcripts")

                    Button(action: {
                        let all = FontSizePreset.allCases
                        let idx = all.firstIndex(of: state.fontSize) ?? 0
                        state.fontSize = all[(idx + 1) % all.count]
                    }) {
                        Text("Aa")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.88))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .help("Cycle Font Size (\(state.fontSize.rawValue))")

                    Divider()
                        .frame(height: 16)
                        .background(Color.white.opacity(0.25))

                    // From Language (100+ Searchable + Downloadable)
                    HStack(spacing: 4) {
                        Text("From:")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.65))
                        Button(action: { state.showFromPicker.toggle() }) {
                            HStack(spacing: 4) {
                                Text(LanguagesCatalog.shortName(for: state.sourceLang))
                                    .font(.system(size: 12, weight: .medium))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 9))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .popover(isPresented: $state.showFromPicker, arrowEdge: .top) {
                            LanguagePickerPopover(state: state, controller: controller, isSource: true)
                        }
                    }

                    // To Language (100+ including Sinhala + Downloadable)
                    HStack(spacing: 4) {
                        Text("To:")
                            .font(.system(size: 12))
                            .foregroundColor(.white.opacity(0.65))
                        Button(action: { state.showToPicker.toggle() }) {
                            HStack(spacing: 4) {
                                Text(LanguagesCatalog.shortName(for: state.targetLang))
                                    .font(.system(size: 12, weight: .medium))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 9))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.14))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .popover(isPresented: $state.showToPicker, arrowEdge: .top) {
                            LanguagePickerPopover(state: state, controller: controller, isSource: false)
                        }
                    }

                    Button(action: { controller.toggleLock() }) {
                        Image(systemName: state.isLocked ? "lock.fill" : "lock.open")
                            .font(.system(size: 12))
                            .foregroundColor(state.isLocked ? .orange : .white.opacity(0.75))
                            .frame(width: 22, height: 24)
                    }
                    .buttonStyle(.plain)
                    .help(state.isLocked ? "Unlock Position" : "Lock Position")

                    // Settings & Downloads & Creator Info
                    Button(action: {
                        controller.refreshApps()
                        controller.refreshDownloadsStatus()
                        state.showSettings.toggle()
                    }) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.88))
                            .frame(width: 24, height: 24)
                    }
                    .buttonStyle(.plain)
                    .popover(isPresented: $state.showSettings, arrowEdge: .top) {
                        VStack(alignment: .leading, spacing: 11) {
                            Text("SpeedTranslate Settings")
                                .font(.headline)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Audio Source")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Picker("", selection: Binding(
                                    get: { state.selectedApp },
                                    set: { controller.switchApp($0) }
                                )) {
                                    ForEach(state.availableApps, id: \.self) { app in
                                        Text(app).tag(app)
                                    }
                                }
                                .labelsHidden()
                                .frame(width: 240)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Translation Speed")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Picker("", selection: Binding(
                                    get: { state.speedPreset },
                                    set: { state.speedPreset = $0; controller.sendConfig() }
                                )) {
                                    ForEach(SpeedPreset.allCases, id: \.self) { preset in
                                        Text(preset.rawValue).tag(preset)
                                    }
                                }
                                .labelsHidden()
                                .frame(width: 240)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Offline AI Model")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                ForEach(ModelPreset.allCases, id: \.self) { preset in
                                    let isCached = state.installedModels.contains(preset.repo)
                                    HStack {
                                        Button(action: { state.modelPreset = preset }) {
                                            HStack(spacing: 6) {
                                                Image(systemName: state.modelPreset == preset ? "checkmark.circle.fill" : "circle")
                                                    .foregroundColor(state.modelPreset == preset ? .green : .secondary)
                                                Text(preset.rawValue)
                                                    .font(.system(size: 12))
                                            }
                                        }
                                        .buttonStyle(.plain)
                                        Spacer()
                                        if isCached {
                                            Text("Ready")
                                                .font(.caption2)
                                                .foregroundColor(.green)
                                        } else {
                                            Button("Download") {
                                                controller.downloadModel(preset.repo)
                                            }
                                            .font(.caption2)
                                            .disabled(state.isDownloading)
                                        }
                                    }
                                }
                            }

                            if !state.downloadStatus.isEmpty {
                                Text(state.downloadStatus)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }

                            Toggle("Auto-save live transcripts", isOn: $state.autoSaveEnabled)
                            Toggle("Show original text subline", isOn: $state.showOriginalSubline)
                            Toggle("Show latency badge", isOn: $state.showLatencyBadge)

                            Divider()

                            // Creator Credits & Links
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Made by Aveesha Senevirathne")
                                    .font(.system(size: 12, weight: .semibold))
                                HStack(spacing: 8) {
                                    Link("X (@AveeshaSen)", destination: URL(string: "https://x.com/AveeshaSen")!)
                                        .font(.caption)
                                    Text("•").foregroundColor(.secondary)
                                    Link("GitHub", destination: URL(string: "https://github.com/aveeshasenevirathne2-hub")!)
                                        .font(.caption)
                                    Text("•").foregroundColor(.secondary)
                                    Link("Telegram", destination: URL(string: "https://t.me/loopsearch")!)
                                        .font(.caption)
                                }
                            }

                            Divider()

                            HStack {
                                Button("Saved Folder") { controller.openSavedFolder() }
                                Spacer()
                                Button("Quit") {
                                    controller.stop()
                                    NSApplication.shared.terminate(nil)
                                }
                                .foregroundColor(.red)
                            }
                        }
                        .padding(14)
                        .frame(width: 275)
                    }

                    // Drag Handle
                    ZStack {
                        WindowDragHandle(isLocked: state.isLocked)
                        Image(systemName: "arrow.up.and.down.and.arrow.left.and.right")
                            .font(.system(size: 11))
                            .foregroundColor(state.isLocked ? .white.opacity(0.25) : .white.opacity(0.8))
                    }
                    .frame(width: 22, height: 22)
                    .help(state.isLocked ? "Position Locked" : "Drag to move anywhere")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .glassEffect(.regular.tint(.black.opacity(0.28)).interactive(), in: Capsule())
            }
            .padding(14)
        }
    }
}

// MARK: - Floating Non-Activating NSPanel

final class FloatingPanel: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        self.isFloatingPanel = true
        self.level = .screenSaver
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        self.isOpaque = false
        self.backgroundColor = .clear
        self.hasShadow = false
        self.isMovableByWindowBackground = true
        self.hidesOnDeactivate = false
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

// MARK: - AppDelegate with Menu Bar Status Item

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    var panel: FloatingPanel!
    var statusItem: NSStatusItem!
    let controller = TranslationController()

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let screen = NSScreen.main ?? NSScreen.screens[0]
        let width: CGFloat = 820
        let height: CGFloat = 340
        let x = screen.visibleFrame.midX - width / 2
        let y = screen.visibleFrame.minY + 36

        panel = FloatingPanel(contentRect: NSRect(x: x, y: y, width: width, height: height))
        let hostingView = NSHostingView(rootView: OverlayView(state: controller.state, controller: controller))
        hostingView.frame = NSRect(x: 0, y: 0, width: width, height: height)
        panel.contentView = hostingView
        panel.orderFrontRegardless()

        controller.panel = panel
        controller.onStatusChange = { [weak self] in
            self?.updateStatusMenu()
        }

        setupMenuBar()
        controller.refreshApps()
        controller.refreshDownloadsStatus()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        updateStatusMenu()
    }

    func updateStatusMenu() {
        if let button = statusItem.button {
            let symbolName = controller.state.isRunning ? "waveform.circle.fill" : "captions.bubble"
            button.image = NSImage(systemSymbolName: symbolName, accessibilityDescription: "SpeedTranslate")
            button.image?.isTemplate = true
        }

        let menu = NSMenu()
        let statusTitle = controller.state.isRunning
            ? (controller.state.isModelReady ? "Status: Listening (Live)" : "Status: Loading Model...")
            : "Status: Idle"
        let headerItem = NSMenuItem(title: statusTitle, action: nil, keyEquivalent: "")
        headerItem.isEnabled = false
        menu.addItem(headerItem)
        menu.addItem(.separator())

        let toggleItem = NSMenuItem(
            title: controller.state.isRunning ? "Stop Live Translation" : "Start Live Translation",
            action: #selector(menuToggleTranslation),
            keyEquivalent: "s"
        )
        toggleItem.target = self
        menu.addItem(toggleItem)

        let overlayItem = NSMenuItem(
            title: controller.state.showOverlay ? "Hide Floating Overlay" : "Show Floating Overlay",
            action: #selector(menuToggleOverlay),
            keyEquivalent: "o"
        )
        overlayItem.target = self
        menu.addItem(overlayItem)

        let lockItem = NSMenuItem(
            title: controller.state.isLocked ? "Unlock Overlay Position" : "Lock Overlay Position",
            action: #selector(menuToggleLock),
            keyEquivalent: "l"
        )
        lockItem.target = self
        menu.addItem(lockItem)

        let ttsItem = NSMenuItem(
            title: controller.state.ttsEnabled ? "Disable Voice Dubbing (TTS)" : "Enable Voice Dubbing (TTS)",
            action: #selector(menuToggleTTS),
            keyEquivalent: "t"
        )
        ttsItem.target = self
        menu.addItem(ttsItem)

        menu.addItem(.separator())

        let copyItem = NSMenuItem(title: "Copy Last Translation", action: #selector(menuCopyLatest), keyEquivalent: "c")
        copyItem.target = self
        menu.addItem(copyItem)

        let folderItem = NSMenuItem(title: "Open Saved Transcripts Folder", action: #selector(menuOpenFolder), keyEquivalent: "")
        folderItem.target = self
        menu.addItem(folderItem)

        let centerItem = NSMenuItem(title: "Center Overlay at Bottom", action: #selector(menuCenterOverlay), keyEquivalent: "")
        centerItem.target = self
        menu.addItem(centerItem)

        menu.addItem(.separator())

        let creditItem = NSMenuItem(title: "Made by Aveesha Senevirathne", action: nil, keyEquivalent: "")
        creditItem.isEnabled = false
        menu.addItem(creditItem)

        let xItem = NSMenuItem(title: "X (@AveeshaSen)", action: #selector(menuOpenX), keyEquivalent: "")
        xItem.target = self
        menu.addItem(xItem)

        let ghItem = NSMenuItem(title: "GitHub", action: #selector(menuOpenGitHub), keyEquivalent: "")
        ghItem.target = self
        menu.addItem(ghItem)

        let tgItem = NSMenuItem(title: "Telegram (@loopsearch)", action: #selector(menuOpenTelegram), keyEquivalent: "")
        tgItem.target = self
        menu.addItem(tgItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit SpeedTranslate", action: #selector(menuQuit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    @objc private func menuToggleTranslation() { controller.toggle() }
    @objc private func menuToggleOverlay() { controller.toggleOverlay() }
    @objc private func menuToggleLock() { controller.toggleLock() }
    @objc private func menuToggleTTS() { controller.state.ttsEnabled.toggle(); updateStatusMenu() }
    @objc private func menuCopyLatest() { controller.copyLatest() }
    @objc private func menuOpenFolder() { controller.openSavedFolder() }
    @objc private func menuCenterOverlay() { controller.centerOverlay() }
    @objc private func menuOpenX() { NSWorkspace.shared.open(URL(string: "https://x.com/AveeshaSen")!) }
    @objc private func menuOpenGitHub() { NSWorkspace.shared.open(URL(string: "https://github.com/aveeshasenevirathne2-hub")!) }
    @objc private func menuOpenTelegram() { NSWorkspace.shared.open(URL(string: "https://t.me/loopsearch")!) }
    @objc private func menuQuit() {
        controller.stop()
        NSApplication.shared.terminate(nil)
    }

    func applicationWillTerminate(_ notification: Notification) {
        controller.stop()
    }
}
