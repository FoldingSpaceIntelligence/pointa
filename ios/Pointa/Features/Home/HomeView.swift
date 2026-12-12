import SwiftUI

struct HomeView: View {
    @ObservedObject var model: HomeViewModel

    private var displayName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
            ?? "pointa"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                statusBanner
                rolePicker
                Divider()

                if let remoteVideoTrack = model.remoteVideoTrack {
                    RemoteVideoSurface(
                        track: remoteVideoTrack,
                        remotePoint: model.remoteAnnotationPoint,
                        canAnnotate: model.mode == .teacher,
                        onPoint: model.sendPoint
                    )
                        .overlay(alignment: .topLeading) {
                            Text("家人正在帮你")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.white)
                                .padding(.horizontal, 10)
                                .frame(height: 30)
                                .background(Color.black.opacity(0.55))
                                .clipShape(Capsule())
                                .padding(10)
                        }
                        .accessibilityLabel("家人的共享屏幕")
                }

                switch model.mode {
                case .learner:
                    learnerSection
                case .teacher:
                    teacherSection
                }

                if model.shouldShowEndSession {
                    Button(role: .destructive) {
                        model.endSession()
                    } label: {
                        Label("结束当前连接", systemImage: "xmark.circle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Divider()
                Text("只指点，不远程控制。房间数字一次有效。")
                    .font(.footnote)
                    .foregroundStyle(Color.pointaMuted)

                #if DEBUG
                NavigationLink {
                    PointerLensLabView()
                } label: {
                    Label("打开指点镜实验", systemImage: "rectangle.inset.filled.and.person.filled")
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                }
                #endif
            }
            .padding(24)
        }
        .background(Color.pointaCanvas.ignoresSafeArea())
        .navigationBarHidden(true)
        .onAppear {
            model.startReplayKitReceiver()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Image(systemName: "hand.point.up.left.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .frame(width: 48, height: 48)
                    .background(Color.pointaOrange)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(displayName)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.pointaInk)
            }
            Text("让家人看清应该点哪里")
                .font(.title3)
                .foregroundStyle(Color.pointaMuted)
        }
    }

    private var statusBanner: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(statusColor)
                .frame(width: 9, height: 9)
            Text(model.phase.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.pointaInk)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.white.opacity(0.72))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private var statusColor: Color {
        switch model.phase {
        case .idle:
            return Color.pointaMuted
        case .connecting, .waiting:
            return Color.orange
        case .paired:
            return Color.pointaGreen
        case .failed:
            return Color.pointaOrange
        }
    }

    private var rolePicker: some View {
        Picker("角色", selection: $model.mode) {
            ForEach(HomeViewModel.Mode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        .disabled(model.isStarting)
    }

    private var learnerSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("生成一个六位数字，等待家人输入")
                .font(.headline)
                .foregroundStyle(Color.pointaInk)

            if let roomCode = model.roomCode {
                roomCodeView(roomCode.value)
            }

            serverField

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("共享这块屏幕")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.pointaInk)
                    Text("点右侧系统按钮开始广播")
                        .font(.caption)
                        .foregroundStyle(Color.pointaMuted)
                }
                Spacer()
                BroadcastPickerView()
                    .frame(width: 48, height: 48)
                    .accessibilityLabel("开始系统屏幕广播")
            }
            .padding(12)
            .background(Color.white.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Button {
                model.start()
            } label: {
                Label(model.isStarting ? "正在连接" : "生成房间数字", systemImage: "number")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(!model.canStart)
        }
    }

    private var teacherSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("输入家人的六位数字")
                .font(.headline)
                .foregroundStyle(Color.pointaInk)

            TextField("000000", text: $model.joinCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .font(.system(size: 30, weight: .semibold, design: .monospaced))
                .multilineTextAlignment(.center)
                .padding(16)
                .background(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .onChange(of: model.joinCode) { _, newValue in
                    model.updateJoinCode(newValue)
                }

            serverField

            Button {
                model.start()
            } label: {
                Label(model.isStarting ? "正在加入" : "加入房间", systemImage: "arrow.right.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(Color.pointaGreen)
            .disabled(!model.canStart)
        }
    }

    @ViewBuilder
    private var serverField: some View {
        if model.needsServerURL {
            VStack(alignment: .leading, spacing: 8) {
                Text("信令地址")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.pointaMuted)
                TextField("wss://…", text: $model.serverURL)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(Color.white.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }

    private func roomCodeView(_ code: String) -> some View {
        HStack(spacing: 8) {
            ForEach(Array(code.enumerated()), id: \.offset) { _, character in
                Text(String(character))
                    .font(.system(size: 26, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.pointaOrange)
                    .frame(width: 40, height: 52)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("房间数字 \(code)")
    }
}
