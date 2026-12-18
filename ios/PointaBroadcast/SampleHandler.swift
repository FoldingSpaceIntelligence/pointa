import CoreImage
import ImageIO
import ReplayKit

final class SampleHandler: RPBroadcastSampleHandler {
    private let imageContext = CIContext(options: [
        .cacheIntermediates: false
    ])
    private var lastFrameTimestamp: CFTimeInterval = 0
    private let stopSignal = BroadcastStopSignal()
    private let frameStore = ScreenFrameStore()
    private var observingStop = false
    private var finished = false

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        super.broadcastStarted(withSetupInfo: setupInfo)
        stopSignal.beginBroadcast()
        frameStore.delete()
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
        frameStore.delete()
        removeStopObserver()
        super.broadcastFinished()
    }

    deinit {
        frameStore.delete()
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
        guard !finished else {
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
        // Keep the broadcast alive when a write fails; the containing app may retry on the next frame.
        frameStore.write(data)
    }

    private var appGroupIdentifier: String {
        Bundle.main.object(forInfoDictionaryKey: "PointaAppGroup") as? String ?? ""
    }

    private func finishForAppRequest() {
        guard !finished else {
            return
        }
        finished = true
        frameStore.delete()
        removeStopObserver()
        finishBroadcastWithError(
            NSError(
                domain: "tech.foldingspace.pointa.broadcast",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "你已结束共享"]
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
