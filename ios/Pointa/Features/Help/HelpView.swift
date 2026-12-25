import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 8) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: PointaSymbol.back)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(Color.pointaInk)
                            .frame(width: PointaTouch.minTarget, height: PointaTouch.minTarget)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(L10n("action_back"))

                    Text(L10n("help_title"))
                        .font(PointaFont.scaled(28, weight: .bold, relativeTo: .title1))
                        .foregroundStyle(Color.pointaInk)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }

                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "lock.shield")
                        .foregroundStyle(Color.pointaGreen)
                    Text(L10n("help_intro"))
                        .font(PointaFont.scaled(13, weight: .medium, relativeTo: .footnote))
                        .foregroundStyle(Color.pointaMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                guideStep(
                    number: 1,
                    title: L10n("help_step1_title"),
                    body: L10n("help_step1_desc")
                )

                guideStep(
                    number: 2,
                    title: L10n("help_step2_title"),
                    body: L10n("help_step2_desc")
                )

                guideStep(
                    number: 3,
                    title: L10n("help_step3_title"),
                    body: L10n("help_step3_desc")
                )

                guideStep(
                    number: 4,
                    title: L10n("help_step4_title"),
                    body: L10n("help_step4_desc")
                )

                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: PointaSymbol.shield)
                            .font(.system(size: 15, weight: .semibold))
                        Text(L10n("help_boundary"))
                            .font(PointaFont.scaled(13.5, weight: .bold, relativeTo: .footnote))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .foregroundStyle(Color.pointaOnDark)
                    Text(L10n("help_boundary_note"))
                        .font(PointaFont.scaled(13, relativeTo: .footnote))
                        .foregroundStyle(Color.pointaOnDarkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 17)
                .padding(.vertical, 15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.pointaDark)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            }
            .padding(24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Color.pointaCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
    }

    private func guideStep(
        number: Int,
        title: String,
        body: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(PointaFont.scaled(15, weight: .bold, relativeTo: .body))
                .foregroundStyle(Color.white)
                .frame(width: 30, height: 30)
                .background(Color.pointaGreen)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(PointaFont.scaled(16, weight: .semibold, relativeTo: .body))
                    .foregroundStyle(Color.pointaInk)
                    .fixedSize(horizontal: false, vertical: true)
                Text(body)
                    .font(PointaFont.scaled(13, relativeTo: .footnote))
                    .foregroundStyle(Color.pointaMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
