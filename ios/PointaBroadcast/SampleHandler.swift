import CoreImage
import ImageIO
import ReplayKit

final class SampleHandler: RPBroadcastSampleHandler {
    private let imageContext = CIContext(options: [
        .cacheIntermediates: false
    ])
    private var lastFrameTimestamp: CFTimeInterval = 0
    private let stopSignal = BroadcastStopSignal()
    private var observingStop = false
    private var finished = false

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        super.broadcastStarted(withSetupInfo: setupInfo)
        stopSignal.beginBroadcast()
        CFNotificationCenterAddObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque(),
            { _, observer, _, _, _ in
                guard let observer else {
                    return
                }
                let handler = Unmanaged<SampleHandler>
                    .fromOpaque(observer)
                    .takeUnretainedValue()
                DispatchQueue.main.async {
                    handler.finishForAppRequest()
                }
            },
            BroadcastStopSignal.notificationName as CFString,
            nil,
            .deliverImmediately
        )
        observingStop = true
    }

    override func broadcastFinished() {
        removeStopObserver()
        super.broadcastFinished()
    }

    deinit {
        removeStopObserver()
    }

    override func processSampleBuffer(
        _ sampleBuffer: CMSampleBuffer,
        with sampleBufferType: RPSampleBufferType
    ) {
        if stopSignal.isStopRequested {
            finishForAppRequest()
            return
        }
        guard sampleBufferType == .video,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }

        let presentationTime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        let timestamp = CMTimeGetSeconds(presentationTime)
        guard timestamp - lastFrameTimestamp >= 0.075 else {
            return
        }
        lastFrameTimestamp = timestamp

        let image = CIImage(cvPixelBuffer: pixelBuffer)
        let longestEdge = max(image.extent.width, image.extent.height)
        guard longestEdge > 0 else {
            return
        }
        let scale = min(1, 1280 / longestEdge)
        let output = image.transformed(
            by: CGAffineTransform(scaleX: scale, y: scale)
        )
        guard let data = imageContext.jpegRepresentation(
            of: output,
            colorSpace: CGColorSpaceCreateDeviceRGB(),
            options: [
                kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.58
            ]
        ) else {
            return
        }
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupIdentifier
        ) else {
            return
        }
        do {
            try data.write(
                to: container.appendingPathComponent("pointa-screen-frame.jpg"),
                options: .atomic
            )
        } catch {
            // Keep the broadcast alive; the containing app may retry on the next frame.
        }
    }

    private func localizedBroadcastString(_ key: String) -> String {
        let bundleID = Bundle.main.bundleIdentifier ?? ""
        let code = bundleID.contains(".global") ? "en" : "zh-Hans"
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"),
           let bundle = Bundle(path: path) {
            return NSLocalizedString(key, bundle: bundle, comment: "")
        }
        return key
    }

    private var appGroupIdentifier: String {
        Bundle.main.object(forInfoDictionaryKey: "PointaAppGroup") as? String ?? ""
    }

    private func finishForAppRequest() {
        guard !finished else {
            return
        }
        finished = true
        removeStopObserver()
        finishBroadcastWithError(
            NSError(
                domain: "tech.foldingspace.pointa.broadcast",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: localizedBroadcastString("broadcast_session_ended")]
            )
        )
    }

    private func removeStopObserver() {
        guard observingStop else {
            return
        }
        observingStop = false
        CFNotificationCenterRemoveObserver(
            CFNotificationCenterGetDarwinNotifyCenter(),
            Unmanaged.passUnretained(self).toOpaque(),
            CFNotificationName(BroadcastStopSignal.notificationName as CFString),
            nil
        )
    }
}
