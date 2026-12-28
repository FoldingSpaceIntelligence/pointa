import ReplayKit
import SwiftUI

struct BroadcastPickerView: UIViewRepresentable {
    var initialSize = CGSize(width: 76, height: 76)

    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let extensionIdentifier = "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(origin: .zero, size: initialSize)
        )
        picker.preferredExtension = extensionIdentifier
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct BroadcastPickerHost: UIViewRepresentable {
    let controller: BroadcastPickerController

    func makeUIView(context: Context) -> BroadcastPickerHostView {
        controller.host
    }

    func updateUIView(_ uiView: BroadcastPickerHostView, context: Context) {}
}

/// Keeps ReplayKit's picker in the window at its natural size and full opacity,
/// which iOS 26 requires before it presents the sheet. An opaque cover hides it.
final class BroadcastPickerHostView: UIView {
    static let pickerSize = CGSize(width: 76, height: 76)

    let picker = RPSystemBroadcastPickerView(
        frame: CGRect(origin: .zero, size: BroadcastPickerHostView.pickerSize)
    )
    let cover = UIView()

    init(coverColor: UIColor) {
        super.init(frame: CGRect(origin: .zero, size: Self.pickerSize))
        backgroundColor = .clear
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        picker.preferredExtension =
            "\(Bundle.main.bundleIdentifier ?? "com.pointa.app.cn").broadcast"
        picker.showsMicrophoneButton = true
        picker.backgroundColor = .clear
        addSubview(picker)
        cover.isOpaque = true
        cover.backgroundColor = coverColor
        addSubview(cover)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        picker.bounds.size = Self.pickerSize
        picker.center = CGPoint(x: bounds.midX, y: bounds.midY)
        cover.frame = bounds.union(picker.frame)
    }
}

/// Opens the system broadcast sheet on behalf of an ordinary app button.
@MainActor
final class BroadcastPickerController: ObservableObject {
    let host: BroadcastPickerHostView
    private var tapCount = 0
    private var pendingTap: Int?
    private var observers: [NSObjectProtocol] = []

    init(coverColor: UIColor) {
        host = BroadcastPickerHostView(coverColor: coverColor)
        #if DEBUG
        observePresentation()
        #endif
    }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    func present() {
        tapCount += 1
        let tap = tapCount
        BroadcastPickerLog.write("tap \(tap) received")
        // Let the button's own touch finish before ReplayKit presents.
        DispatchQueue.main.async { [weak self] in
            self?.trigger(tap: tap, retry: true)
        }
    }

    private func trigger(tap: Int, retry: Bool) {
        let picker = host.picker
        guard picker.window != nil else {
            if retry {
                DispatchQueue.main.async { [weak self] in
                    self?.trigger(tap: tap, retry: false)
                }
            } else {
                BroadcastPickerLog.write("tap \(tap) skipped: picker not in window")
            }
            return
        }
        host.layoutIfNeeded()
        picker.setNeedsLayout()
        picker.layoutIfNeeded()
        guard let button = BroadcastPickerButtonLocator.firstButton(in: picker) else {
            BroadcastPickerLog.write("tap \(tap) skipped: no picker button")
            return
        }
        BroadcastPickerLog.write(
            "tap \(tap) trigger enabled=\(button.isEnabled) frame=\(button.frame) alpha=\(picker.alpha)"
        )
        #if DEBUG
        if let previous = pendingTap {
            BroadcastPickerLog.write("tap \(previous) sheet not observed before next tap")
        }
        #endif
        pendingTap = tap
        BroadcastPickerButtonLocator.trigger(in: picker)
        #if DEBUG
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self, self.pendingTap == tap else {
                return
            }
            self.pendingTap = nil
            let presented = self.host.window?.rootViewController?.presentedViewController
            let state = UIApplication.shared.applicationState.rawValue
            BroadcastPickerLog.write(
                "tap \(tap) sheet not observed state=\(state) presented=\(presented.map { "\(type(of: $0))" } ?? "none")"
            )
        }
        #endif
    }

    private func observePresentation() {
        let center = NotificationCenter.default
        let names: [(Notification.Name, String, Bool)] = [
            (UIApplication.willResignActiveNotification, "app willResignActive", true),
            (UIApplication.didBecomeActiveNotification, "app didBecomeActive", false),
            (UIWindow.didResignKeyNotification, "window didResignKey", true),
            (UIWindow.didBecomeVisibleNotification, "window didBecomeVisible", true),
            (UIWindow.didBecomeHiddenNotification, "window didBecomeHidden", false)
        ]
        observers = names.map { name, label, opens in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] note in
                let source = note.object.map { "\(type(of: $0))" } ?? "-"
                MainActor.assumeIsolated {
                    guard let self else {
                        return
                    }
                    if opens, let tap = self.pendingTap {
                        self.pendingTap = nil
                        BroadcastPickerLog.write("tap \(tap) sheet likely appeared (\(label) \(source))")
                    } else {
                        BroadcastPickerLog.write("\(label) \(source)")
                    }
                }
            }
        }
    }
}

enum BroadcastPickerLog {
    static func write(_ message: @autoclosure () -> String) {
        #if DEBUG
        let line = "[BroadcastPicker] \(String(format: "%.3f", Date().timeIntervalSince1970)) \(message())\n"
        FileHandle.standardError.write(Data(line.utf8))
        guard let directory = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return
        }
        let url = directory.appendingPathComponent("broadcast-picker.log")
        if let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            if let size = try? handle.seekToEnd(), size > 256_000 {
                try? handle.truncate(atOffset: 0)
            }
            try? handle.write(contentsOf: Data(line.utf8))
        } else {
            try? Data(line.utf8).write(to: url)
        }
        #endif
    }
}

enum BroadcastPickerButtonLocator {
    @discardableResult
    static func trigger(in root: UIView) -> Bool {
        // ReplayKit exposes no public "open picker" method; its button listens
        // for `touchUpInside` only.
        guard let button = firstButton(in: root) else {
            return false
        }
        button.sendActions(for: .touchUpInside)
        return true
    }

    static func firstButton(in root: UIView) -> UIButton? {
        if let button = root as? UIButton {
            return button
        }
        for subview in root.subviews {
            if let button = firstButton(in: subview) {
                return button
            }
        }
        return nil
    }
}

struct BroadcastStartButton: View {
    var body: some View {
        VStack(spacing: 10) {
            Text("开始共享屏幕")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.pointaInk)
            BroadcastPickerView()
                .frame(width: 82, height: 82)
            Text("点击录制按钮，在系统弹窗选择“指点一下”")
                .font(.system(size: 12))
                .foregroundStyle(Color.pointaMuted)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .background(Color.pointaCreamDeep)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("开始共享屏幕")
        .accessibilityHint("打开系统广播选择器")
    }
}
