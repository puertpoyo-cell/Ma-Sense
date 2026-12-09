import SwiftUI

/// D55 (1.0 품질 점검, 접근성 최대 글자 시뮬레이터 촬영): 폼의 "이름 — 값" 행이 접근성 글자 크기에서 한 줄에 끼면
/// "투약 목요일 오후 / 요일 8:00"처럼 이름과 값이 엇갈려 읽히고, 날짜 고르기는 이름이 "시 / 각"으로 한 글자씩 쪼개진다.
/// 접근성 크기(AX1 이상)에서만 이름을 위, 값을 아래로 쌓는다. 그 밖의 크기는 시스템 모양 그대로
struct StackedAtAccessibilityLabeledContentStyle: LabeledContentStyle {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func makeBody(configuration: Configuration) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.s1) {
                configuration.label
                configuration.content
                    .foregroundStyle(Color.inkSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            LabeledContent(configuration)
        }
    }
}

/// 날짜·시각 고르기. 접근성 크기에서는 이름을 위에 두고 아래에 고르기 칸만 (`compact` 모양 그대로)
struct StackedAtAccessibilityDatePickerStyle: DatePickerStyle {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func makeBody(configuration: Configuration) -> some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.s2) {
                configuration.label
                picker(configuration)
                    .labelsHidden()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            picker(configuration)
        }
    }

    /// 안쪽은 늘 `.compact`로 못 박는다 (이 모양이 환경으로 다시 들어와 자기 자신을 부르지 않게)
    @ViewBuilder
    private func picker(_ configuration: Configuration) -> some View {
        Group {
            switch (configuration.minimumDate, configuration.maximumDate) {
            case let (min?, max?) where min <= max:
                DatePicker(selection: configuration.$selection, in: min...max, displayedComponents: configuration.displayedComponents) { configuration.label }
            case let (min?, _):
                DatePicker(selection: configuration.$selection, in: min..., displayedComponents: configuration.displayedComponents) { configuration.label }
            case let (_, max?):
                DatePicker(selection: configuration.$selection, in: ...max, displayedComponents: configuration.displayedComponents) { configuration.label }
            default:
                DatePicker(selection: configuration.$selection, displayedComponents: configuration.displayedComponents) { configuration.label }
            }
        }
        .datePickerStyle(.compact)
    }
}

extension View {
    /// 앱 전체(루트)에 한 번. 폼 행과 날짜 고르기가 접근성 글자 크기에서 위아래로 쌓인다
    func stacksFormRowsAtAccessibilitySizes() -> some View {
        labeledContentStyle(StackedAtAccessibilityLabeledContentStyle())
            .datePickerStyle(StackedAtAccessibilityDatePickerStyle())
    }
}
