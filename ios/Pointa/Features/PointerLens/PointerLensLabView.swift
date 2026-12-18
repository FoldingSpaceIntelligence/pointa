import SwiftUI

struct PointerLensLabView: View {
    @State private var lensFrame = CGRect.zero
    @State private var isLensVisible = true
    @State private var target = CGPoint(x: 0.9, y: 0.075)
    @State private var zoom: CGFloat = 2.2

    var body: some View {
        VStack(spacing: 0) {
            controls
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(Color.pointaCanvas)

            GeometryReader { proxy in
                ZStack(alignment: .top) {
                    MockLearnerScreen()

                    PointerLensOverlay(
                        frame: $lensFrame,
                        isVisible: $isLensVisible,
                        target: target,
                        zoom: zoom,
                        sourceAspect: proxy.size.width / proxy.size.height
                    ) { contentSize in
                        MockLearnerScreen(contentSize: contentSize)
                    }
                }
            }
        }
        .navigationTitle(L10n("lens_lab_title"))
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.pointaCanvas)
    }

    private var controls: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    target = randomTarget()
                    isLensVisible = true
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            } label: {
                Label(L10n("lens_lab_point"), systemImage: "hand.point.up.left.fill")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.pointaOrange)

            Button {
                withAnimation(.easeOut(duration: 0.2)) {
                    isLensVisible.toggle()
                }
            } label: {
                Image(systemName: isLensVisible ? "eye.slash" : "eye")
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(L10n(isLensVisible ? "lens_lab_hide" : "lens_lab_show"))

            Spacer(minLength: 0)

            Text("2.2×")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.pointaMuted)
                .padding(.horizontal, 10)
                .frame(height: 34)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .accessibilityLabel(L10n("lens_lab_zoom"))
        }
    }

    private func randomTarget() -> CGPoint {
        let candidates = [
            CGPoint(x: 0.9, y: 0.075),
            CGPoint(x: 0.16, y: 0.17),
            CGPoint(x: 0.5, y: 0.64),
            CGPoint(x: 0.78, y: 0.84)
        ]
        return candidates.randomElement() ?? candidates[0]
    }
}

private struct MockLearnerScreen: View {
    var contentSize: CGSize?

    var body: some View {
        GeometryReader { proxy in
            let size = contentSize ?? proxy.size
            ZStack(alignment: .topLeading) {
                Color(red: 0.97, green: 0.975, blue: 0.96)

                VStack(spacing: 0) {
                    HStack {
                        Text("‹")
                            .font(.system(size: 24))
                            .foregroundStyle(Color.pointaGreen)
                        Spacer()
                        Text(L10n("lens_lab_photos"))
                            .font(.headline)
                        Spacer()
                        Text(L10n("lens_lab_done"))
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 15)
                            .frame(height: 32)
                            .background(Color.pointaGreen)
                            .clipShape(Capsule())
                    }
                    .padding(.horizontal, size.width * 0.045)
                    .frame(height: size.height * 0.075)
                    .background(Color.white)

                    photo
                        .frame(height: size.height * 0.34)
                        .padding(.horizontal, size.width * 0.035)
                        .padding(.top, size.height * 0.018)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(L10n("lens_lab_photo_title"))
                            .font(.system(size: size.width * 0.045, weight: .bold))
                        Text(L10n("lens_lab_photo_meta"))
                            .font(.system(size: size.width * 0.029))
                            .foregroundStyle(Color.pointaMuted)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, size.width * 0.05)
                    .padding(.vertical, size.height * 0.02)

                    ForEach([L10n("lens_lab_share"), L10n("lens_lab_add_album"), L10n("lens_lab_delete_photo")], id: \.self) { title in
                        HStack {
                            Text(title)
                                .font(.system(size: size.width * 0.034))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: size.width * 0.025))
                                .foregroundStyle(Color.pointaMuted.opacity(0.55))
                        }
                        .padding(.horizontal, size.width * 0.05)
                        .frame(height: size.height * 0.066)
                        .overlay(alignment: .top) {
                            Divider()
                        }
                    }
                    Spacer()
                }

            }
        }
    }

    private var photo: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(red: 0.55, green: 0.70, blue: 0.65), location: 0),
                    .init(color: Color(red: 0.82, green: 0.67, blue: 0.44), location: 0.45),
                    .init(color: Color(red: 0.76, green: 0.38, blue: 0.29), location: 0.72),
                    .init(color: Color(red: 0.37, green: 0.45, blue: 0.47), location: 1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Capsule()
                .fill(Color(red: 0.96, green: 0.91, blue: 0.82))
                .frame(width: 88, height: 160)
                .rotationEffect(.degrees(6))
                .offset(x: 64, y: 52)
        }
        .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
    }

}
