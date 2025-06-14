# Master Sampler - Performance Optimization Guide

This document outlines the performance issues and their solutions in the Master Sampler project, with a focus on UI performance and audio processing.

## Table of Contents
1. [Audio Processing Issues](#audio-processing-issues)
2. [UI Performance Issues](#ui-performance-issues)
3. [Implementation Examples](#implementation-examples)

## Audio Processing Issues

### 1. Audio Session Management
**Issue:** Audio session configuration is done synchronously on the main thread, causing UI lag and potential audio glitches.

**Solution:** Implement asynchronous audio session management with proper error handling and state tracking.

**File:** `Master Sampler/Class/AudioSessionManager.swift`
```swift
import AVFoundation
import Foundation

class AudioSessionManager {
    static let shared = AudioSessionManager()
    private let audioSession = AVAudioSession.sharedInstance()
    private var isConfigured = false
    
    // Configuration options for flexible audio setup
    struct Configuration {
        let category: AVAudioSession.Category
        let mode: AVAudioSession.Mode
        let options: AVAudioSession.CategoryOptions
        let sampleRate: Double
        let ioBufferDuration: TimeInterval
        
        static let defaultConfig = Configuration(
            category: .playback,
            mode: .default,
            options: [.mixWithOthers, .allowBluetooth, .allowAirPlay],
            sampleRate: 44100,
            ioBufferDuration: 0.004
        )
        
        static let lowLatencyConfig = Configuration(
            category: .playback,
            mode: .default,
            options: [.mixWithOthers],
            sampleRate: 48000,
            ioBufferDuration: 0.002
        )
    }
    
    func configureAudioSession(config: Configuration = .defaultConfig) async throws {
        guard !isConfigured else { return }
        
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try self.audioSession.setCategory(
                        config.category,
                        mode: config.mode,
                        options: config.options
                    )
                    try self.audioSession.setActive(true)
                    try self.audioSession.setPreferredSampleRate(config.sampleRate)
                    try self.audioSession.setPreferredIOBufferDuration(config.ioBufferDuration)
                    
                    self.isConfigured = true
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: AudioError.sessionConfigurationFailed(error))
                }
            }
        }
    }
    
    func deactivateSession() async throws {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try self.audioSession.setActive(false)
                    self.isConfigured = false
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: AudioError.sessionDeactivationFailed(error))
                }
            }
        }
    }
}

// Custom error types for better error handling
enum AudioError: Error {
    case sessionConfigurationFailed(Error)
    case sessionDeactivationFailed(Error)
    case playbackFailed(Error)
    
    var localizedDescription: String {
        switch self {
        case .sessionConfigurationFailed(let error):
            return "Failed to configure audio session: \(error.localizedDescription)"
        case .sessionDeactivationFailed(let error):
            return "Failed to deactivate audio session: \(error.localizedDescription)"
        case .playbackFailed(let error):
            return "Playback failed: \(error.localizedDescription)"
        }
    }
}
```

**Usage Example:**
```swift
class AudioPlayer {
    private let sessionManager = AudioSessionManager.shared
    
    init() {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        Task {
            do {
                // Use low latency configuration for better performance
                try await sessionManager.configureAudioSession(config: .lowLatencyConfig)
                print("✅ Audio session configured successfully")
            } catch {
                print("❌ Audio session configuration failed: \(error.localizedDescription)")
            }
        }
    }
    
    func cleanup() {
        Task {
            do {
                try await sessionManager.deactivateSession()
                print("✅ Audio session deactivated")
            } catch {
                print("❌ Failed to deactivate audio session: \(error.localizedDescription)")
            }
        }
    }
}
```

### 2. Audio Player Memory Management
**Issue:** Strong references to audio resources causing memory leaks and inefficient resource cleanup.

**Solution:** Implement proper memory management with weak references and comprehensive cleanup.

**File:** `Master Sampler/Class/Player.swift`
```swift
import AVFoundation
import Foundation

class Player {
    private weak var player: AVAudioPlayer?
    private var audioBuffer: AVAudioPCMBuffer?
    private let cleanupQueue = DispatchQueue(label: "com.mastersampler.cleanup")
    private let audioSession = AVAudioSession.sharedInstance()
    
    // Audio player state
    private(set) var isPlaying = false
    private(set) var currentTime: TimeInterval = 0
    private(set) var duration: TimeInterval = 0
    
    // Configuration
    struct Configuration {
        let volume: Float
        let numberOfLoops: Int
        let enableMetering: Bool
        
        static let `default` = Configuration(
            volume: 1.0,
            numberOfLoops: 0,
            enableMetering: true
        )
    }
    
    init(configuration: Configuration = .default) {
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
        } catch {
            print("❌ Failed to setup audio session: \(error)")
        }
    }
    
    func loadAudio(from url: URL) throws {
        cleanupResources()
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.volume = 1.0
            player?.isMeteringEnabled = true
            duration = player?.duration ?? 0
        } catch {
            throw AudioError.playbackFailed(error)
        }
    }
    
    func play() throws {
        guard let player = player else {
            throw AudioError.playbackFailed(NSError(domain: "Player", code: -1, userInfo: [NSLocalizedDescriptionKey: "Player not initialized"]))
        }
        
        if !player.play() {
            throw AudioError.playbackFailed(NSError(domain: "Player", code: -2, userInfo: [NSLocalizedDescriptionKey: "Failed to play audio"]))
        }
        
        isPlaying = true
    }
    
    func pause() {
        player?.pause()
        isPlaying = false
    }
    
    func stop() {
        player?.stop()
        player?.currentTime = 0
        isPlaying = false
    }
    
    func setVolume(_ volume: Float) {
        player?.volume = max(0, min(1, volume))
    }
    
    deinit {
        cleanupResources()
    }
    
    private func cleanupResources() {
        cleanupQueue.async { [weak self] in
            self?.player?.stop()
            self?.player = nil
            self?.audioBuffer = nil
            self?.isPlaying = false
            self?.currentTime = 0
            self?.duration = 0
        }
    }
    
    func prepareForReuse() {
        cleanupResources()
    }
}
```

**Usage Example:**
```swift
class SoundManager {
    private var player: Player?
    private let audioQueue = DispatchQueue(label: "com.mastersampler.audio")
    
    func playSound(named name: String) async throws {
        // Cleanup previous player
        player?.prepareForReuse()
        
        // Create new player with custom configuration
        let config = Player.Configuration(
            volume: 0.8,
            numberOfLoops: 0,
            enableMetering: true
        )
        player = Player(configuration: config)
        
        // Load and play audio
        if let url = Bundle.main.url(forResource: name, withExtension: "mp3") {
            try player?.loadAudio(from: url)
            try player?.play()
        }
    }
    
    func stopSound() {
        player?.stop()
    }
    
    func cleanup() {
        player?.prepareForReuse()
        player = nil
    }
}
```

## UI Performance Issues

### 1. List View Optimization
**Issue:** Large lists causing performance issues and memory problems.

**Solution:** Implement pagination, proper state management, and optimized list rendering.

**File:** `Master Sampler/Views/SoundListView.swift`
```swift
import SwiftUI
import Foundation

class SoundListViewModel: ObservableObject {
    @Published private(set) var sounds: [SoundModel] = []
    @Published private(set) var isLoading = false
    @Published private(set) var error: Error?
    
    private let loader = SoundsLoader()
    private var currentPage = 0
    private let pageSize = 20
    private var hasMorePages = true
    
    func loadInitialSounds() async {
        guard !isLoading else { return }
        
        await MainActor.run { isLoading = true }
        
        do {
            let initialSounds = try await loader.loadSounds(page: 0)
            await MainActor.run {
                self.sounds = initialSounds
                self.currentPage = 0
                self.hasMorePages = initialSounds.count == pageSize
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = error
                self.isLoading = false
            }
        }
    }
    
    func loadNextPage() async {
        guard !isLoading && hasMorePages else { return }
        
        await MainActor.run { isLoading = true }
        
        do {
            let nextPage = currentPage + 1
            let newSounds = try await loader.loadSounds(page: nextPage)
            
            await MainActor.run {
                self.sounds.append(contentsOf: newSounds)
                self.currentPage = nextPage
                self.hasMorePages = newSounds.count == pageSize
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.error = error
                self.isLoading = false
            }
        }
    }
}

struct SoundListView: View {
    @StateObject private var viewModel = SoundListViewModel()
    
    var body: some View {
        List {
            ForEach(viewModel.sounds) { sound in
                SoundRow(sound: sound)
                    .id(sound.id)
            }
            
            if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            
            if viewModel.hasMorePages {
                Color.clear
                    .frame(height: 1)
                    .onAppear {
                        Task {
                            await viewModel.loadNextPage()
                        }
                    }
            }
        }
        .refreshable {
            await viewModel.loadInitialSounds()
        }
        .task {
            await viewModel.loadInitialSounds()
        }
        .alert("Error", isPresented: .constant(viewModel.error != nil)) {
            Button("OK") {
                viewModel.error = nil
            }
        } message: {
            if let error = viewModel.error {
                Text(error.localizedDescription)
            }
        }
    }
}

// Optimized row view
struct SoundRow: View {
    let sound: SoundModel
    
    var body: some View {
        HStack {
            Text(sound.name)
                .font(.headline)
            Spacer()
            Text(sound.text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 8)
    }
}
```

**Usage Example:**
```swift
struct ContentView: View {
    var body: some View {
        NavigationView {
            SoundListView()
                .navigationTitle("Sounds")
                .navigationBarTitleDisplayMode(.large)
        }
    }
}
```

### 2. Resource Loading Optimization
**Issue:** Synchronous asset loading causing UI freezes and poor user experience.

**Solution:** Implement asynchronous asset loading with caching and proper error handling.

**File:** `Master Sampler/Loaders/AssetLoader.swift`
```swift
import UIKit
import Foundation

class AssetLoader {
    static let shared = AssetLoader()
    private let cache = NSCache<NSString, UIImage>()
    private let loadingQueue = DispatchQueue(label: "com.mastersampler.assetloading", qos: .userInitiated)
    
    // Asset loading configuration
    struct Configuration {
        let maxCacheSize: Int
        let maxConcurrentLoads: Int
        
        static let `default` = Configuration(
            maxCacheSize: 100 * 1024 * 1024, // 100MB
            maxConcurrentLoads: 4
        )
    }
    
    private let config: Configuration
    
    init(configuration: Configuration = .default) {
        self.config = configuration
        cache.totalCostLimit = configuration.maxCacheSize
    }
    
    func loadImage(named name: String) async throws -> UIImage {
        let cacheKey = name as NSString
        
        // Check cache first
        if let cachedImage = cache.object(forKey: cacheKey) {
            return cachedImage
        }
        
        // Load image asynchronously
        return try await withCheckedThrowingContinuation { continuation in
            loadingQueue.async {
                if let image = UIImage(named: name) {
                    self.cache.setObject(image, forKey: cacheKey)
                    continuation.resume(returning: image)
                } else {
                    continuation.resume(throwing: AssetError.imageNotFound(name))
                }
            }
        }
    }
    
    func preloadImages(_ names: [String]) {
        Task {
            await withTaskGroup(of: Void.self) { group in
                for name in names {
                    group.addTask {
                        _ = try? await self.loadImage(named: name)
                    }
                }
            }
        }
    }
    
    func clearCache() {
        cache.removeAllObjects()
    }
}

enum AssetError: Error {
    case imageNotFound(String)
    case loadingFailed(Error)
    
    var localizedDescription: String {
        switch self {
        case .imageNotFound(let name):
            return "Image not found: \(name)"
        case .loadingFailed(let error):
            return "Failed to load image: \(error.localizedDescription)"
        }
    }
}
```

**Usage Example:**
```swift
struct ImageView: View {
    let imageName: String
    @State private var image: UIImage?
    @State private var isLoading = false
    @State private var error: Error?
    
    var body: some View {
        Group {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if error != nil {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundColor(.red)
            }
        }
        .task {
            await loadImage()
        }
    }
    
    private func loadImage() async {
        isLoading = true
        error = nil
        
        do {
            image = try await AssetLoader.shared.loadImage(named: imageName)
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
}

// Usage in a view
struct ContentView: View {
    var body: some View {
        VStack {
            ImageView(imageName: "background")
                .frame(height: 200)
            
            // Preload images
            .onAppear {
                AssetLoader.shared.preloadImages([
                    "icon1",
                    "icon2",
                    "icon3"
                ])
            }
        }
    }
}
```

## Implementation Examples

### 1. Audio Session Setup
```swift
// In your app delegate or scene delegate
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    // Configure audio session
    Task {
        do {
            try await AudioSessionManager.shared.configureAudioSession(config: .lowLatencyConfig)
        } catch {
            print("❌ Failed to configure audio session: \(error)")
        }
    }
    return true
}
```

### 2. Sound Playback
```swift
class SoundViewController: UIViewController {
    private let soundManager = SoundManager()
    
    func playSound() {
        Task {
            do {
                try await soundManager.playSound(named: "kick")
            } catch {
                print("❌ Failed to play sound: \(error)")
            }
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        soundManager.cleanup()
    }
}
```

### 3. List View Implementation
```swift
struct SoundLibraryView: View {
    @StateObject private var viewModel = SoundListViewModel()
    
    var body: some View {
        SoundListView()
            .navigationTitle("Sound Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Refresh") {
                        Task {
                            await viewModel.loadInitialSounds()
                        }
                    }
                }
            }
    }
}
```

### 4. Image Loading
```swift
struct SoundDetailView: View {
    let sound: SoundModel
    
    var body: some View {
        VStack {
            ImageView(imageName: sound.imageName)
                .frame(height: 200)
            
            Text(sound.name)
                .font(.title)
            
            Text(sound.description)
                .font(.body)
        }
        .padding()
    }
}
``` 