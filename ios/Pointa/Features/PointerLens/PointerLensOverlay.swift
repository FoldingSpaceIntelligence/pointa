import SwiftUI

struct PointerLensOverlay<Content: View>: View {
    @Binding var frame: CGRect
    @Binding var isVisible: Bool
    let target: CGPoint?
    var strokes: [StrokeAnnotation] = []
    let zoom: CGFloat
    let sourceAspect: CGFloat
    let content: (CGSize) -> Content

    @State private var dragStartFrame: CGRect?
    @State private var resizeStartSize: CGSize?

    var body: some View {
        GeometryReader { proxy in
            let container = CGRect(origin: .zero, size: proxy.size)
            if isVisible {
                lens(container: container)
                    .position(x: frame.midX, y: frame.midY)
                    .onAppear {
                        placeIfNeeded(in: container)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(L10n("lens_a11y_label"))
                    .accessibilityHint(L10n("lens_a11y_hint"))
            }
        }
    }

    private func lens(container: CGRect) -> some View {
        let innerSize = CGSize(
            width: max(1, frame.width - 18),
            height: max(1, frame.height - 66)
        )
        let viewportAspect = innerSize.width / innerSize.height
        let region = PointerLensGeometry.focusedRegion(
            target: target ?? CGPoint(x: 0.5, y: 0.5),
            zoom: target == nil ? 1 : zoom,
            sourceAspect: sourceAspect,
            viewportAspect: viewportAspect
        )
        let scaledContentSize = CGSize(
            width: innerSize.width / region.width,
            height: innerSize.height / region.height
        )
        let marker = target.map {
            PointerLensGeometry.lensPoint(for: $0, region: region)
        }

        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color.pointaGreen)
                    .frame(width: 7, height: 7)
                Text(L10n("lens_brand"))
                    .font(PointaFont.scaled(11, weight: .bold, relativeTo: .caption2))
                    .foregroundStyle(Color.pointaMuted)
                Spacer(minLength: 4)
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isVisible = false
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(L10n("lens_close_a11y"))
            }
            .frame(height: 28)

            ZStack(alignment: .topLeading) {
                content(scaledContentSize)
                    .frame(
                        width: scaledContentSize.width,
                        height: scaledContentSize.height,
                        alignment: .topLeading
                    )
                    .offset(
                        x: -region.minX * scaledContentSize.width,
                        y: -region.minY * scaledContentSize.height
                    )

                if let marker {
                    Circle()
                        .stroke(Color.pointaOrange, lineWidth: max(2, frame.width / 92))
                        .background(
                            Circle()
                                .stroke(Color.white.opacity(0.85), lineWidth: 1)
                        )
                        .frame(width: 38, height: 38)
                        .position(
                            x: marker.x * innerSize.width,
                            y: marker.y * innerSize.height
                        )
                        .shadow(color: Color.pointaOrange.opacity(0.25), radius: 5)
                        .accessibilityHidden(true)
                }

                Canvas { context, _ in
                    for stroke in strokes {
                        let points = stroke.points.map {
                            PointerLensGeometry.lensPoint(
                                for: CGPoint(x: $0.x, y: $0.y),
                                region: region
                            )
                        }
                        guard let first = points.first else {
                            continue
                        }
                        var path = Path()
                        path.move(
                            to: CGPoint(
                                x: first.x * innerSize.width,
                                y: first.y * innerSize.height
                            )
                        )
                        for point in points.dropFirst() {
                            path.addLine(
                                to: CGPoint(
                                    x: point.x * innerSize.width,
                                    y: point.y * innerSize.height
                                )
                            )
                        }
                        context.stroke(
                            path,
                            with: .color(Color.pointaOrange),
                            style: StrokeStyle(
                                lineWidth: max(2, stroke.width * 0.3),
                                lineCap: .round,
                                lineJoin: .round
                            )
                        )
                    }
                }
            }
            .frame(width: innerSize.width, height: innerSize.height, alignment: .topLeading)
            .clipped()
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.black.opacity(0.12), lineWidth: 1)
            }

            HStack(spacing: 7) {
                Circle()
                    .fill(Color.pointaOrange)
                    .frame(width: 8, height: 8)
                Text(L10n(target == nil ? "lens_waiting_teacher" : "lens_hint_teacher_points"))
                    .font(PointaFont.scaled(13, weight: .semibold, relativeTo: .body))
                    .foregroundStyle(Color.pointaInk)
                    .lineLimit(2)
            }
            .padding(.leading, 2)

            Spacer(minLength: 0)
        }
        .padding(9)
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .background(.ultraThickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .bottomTrailing) {
            resizeHandle(container: container)
        }
        .shadow(color: Color.black.opacity(0.22), radius: 18, y: 10)
        .gesture(dragGesture(container: container))
    }

    private func dragGesture(container: CGRect) -> some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                if dragStartFrame == nil {
                    dragStartFrame = frame
                }
                guard let start = dragStartFrame else {
                    return
                }
                let candidate = CGRect(
                    x: start.minX + value.translation.width,
                    y: start.minY + value.translation.height,
                    width: start.width,
                    height: start.height
                )
                frame = PointerLensGeometry.clampedLensFrame(candidate, in: container)
            }
            .onEnded { _ in
                dragStartFrame = nil
            }
    }

    private func resizeHandle(container: CGRect) -> some View {
        ZStack {
            Rectangle()
                .fill(Color.clear)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            Image(systemName: "arrow.down.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.pointaMuted)
                .frame(width: 28, height: 28)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
        .gesture(
            DragGesture(minimumDistance: 1)
                .onChanged { value in
                    if resizeStartSize == nil {
                        resizeStartSize = frame.size
                    }
                    guard let start = resizeStartSize else {
                        return
                    }
                    let minWidth: CGFloat = 172
                    let minHeight: CGFloat = 218
                    let maxWidth = min(320, container.width - 8)
                    let maxHeight = min(390, container.height - 8)
                    let size = CGSize(
                        width: min(max(start.width + value.translation.width, minWidth), maxWidth),
                        height: min(max(start.height + value.translation.height, minHeight), maxHeight)
                    )
                    let candidate = CGRect(
                        x: frame.minX,
                        y: frame.minY,
                        width: size.width,
                        height: size.height
                    )
                    frame = PointerLensGeometry.clampedLensFrame(candidate, in: container)
                }
                .onEnded { _ in
                    resizeStartSize = nil
                }
        )
        .accessibilityLabel(L10n("lens_resize_a11y"))
        .accessibilityHint(L10n("lens_resize_hint"))
    }

    private func placeIfNeeded(in container: CGRect) {
        guard frame.width == 0, container.width > 0, container.height > 0 else {
            return
        }
        let width = min(204, container.width - 32)
        let height = min(270, container.height - 150)
        frame = CGRect(
            x: container.maxX - width - 16,
            y: min(container.maxY - height - 24, container.maxY * 0.48),
            width: width,
            height: height
        )
        frame = PointerLensGeometry.clampedLensFrame(frame, in: container)
    }
}
