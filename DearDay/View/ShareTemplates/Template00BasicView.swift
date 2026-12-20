//
//  Template00BasicView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 00 — 기본. 1.2.x까지의 "상세 화면 캡처" 공유를 그대로 쓴다: 예전 `ShareDDayImageCardView`를
/// 예전 `snapshot()`으로 기기 화면 크기 그대로 캡처한다 (`snapshot(data:)`).
/// 시트 미리보기에서는 같은 카드를 아이폰 pt 단위(`pointWidth`)로 레이아웃해 보여준다.
struct Template00BasicView: View {
    let data: ShareTemplateData

    /// 미리보기 레이아웃 기준이 되는 아이폰 폭 (pt)
    static let pointWidth: CGFloat = 402

    var body: some View {
        ShareDDayImageCardView(
            dDayItem: data.dDayItem,
            dDayText: data.dDayText,
            dDayImage: Self.photo(for: data)
        )
        .shareSlotTappable(0)
        .frame(width: Self.pointWidth)
    }

    /// 예전과 똑같은 방식으로 만든 공유 이미지
    @MainActor
    static func snapshot(data: ShareTemplateData) -> UIImage {
        ShareDDayImageCardView(
            dDayItem: data.dDayItem,
            dDayText: data.dDayText,
            dDayImage: photo(for: data)
        )
        .snapshot()
    }

    /// 카드에 넣을 사진. 공유 시트에서 사진을 편집하지 않았으면 예전처럼 원본 그대로이고,
    /// 위치·확대·자르기나 흑백을 바꿨으면 그 결과를 이미지로 구워 넣는다.
    @MainActor
    private static func photo(for data: ShareTemplateData) -> UIImage? {
        guard let photo = data.photo else { return nil }
        let adjustment = data.photoAdjustment(forSlot: 0)
        let grayscale = data.isPhotoGrayscale(for: .basic)
        guard adjustment != PhotoAdjustment() || grayscale else { return photo }

        let width = photo.size.width
        let renderer = ImageRenderer(
            content: FlexibleAdjustedPhoto(image: photo, adjustment: adjustment, grayscale: grayscale)
                .frame(width: width)
        )
        renderer.scale = photo.scale
        return renderer.uiImage ?? photo
    }
}

/// 1.2.x의 공유 카드 그대로 (상세 화면 카드 + "Dear Day" 헤더)
private struct ShareDDayImageCardView: View {
    var dDayItem: DDayItem
    var dDayText: String
    var dDayImage: UIImage?

    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Text("Dear Day")
                    .foregroundStyle(.gray)
                    .font(.headline)
            }
            .padding(.horizontal, 24)

            DDayImageCardView(dDayItem: dDayItem, dDayText: dDayText, dDayImage: dDayImage)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(colorScheme == .light ? Color.white : Color.black)
                        .shadow(color: Color.gray.opacity(0.5), radius: 6, x: 0, y: 3)
                )
                .padding(.horizontal)
        }
    }
}

private extension View {
    /// 1.2.x의 `View.snapshot()`과 같은 결과 — 기기 화면 크기·배율로, 기기의 다크 모드와 글자 크기 설정을
    /// 그대로 따라 캡처한다. 예전처럼 화면에 붙지 않은 `UIHostingController`를 `drawHierarchy`로 그리면
    /// 최신 iOS에서 빈 이미지가 나와서 `ImageRenderer`로 그린다.
    @MainActor
    func snapshot() -> UIImage {
        let screen = UIScreen.main
        let traits = screen.traitCollection
        let renderer = ImageRenderer(
            content: self
                .frame(width: screen.bounds.width, height: screen.bounds.height)
                .environment(\.colorScheme, traits.userInterfaceStyle == .dark ? .dark : .light)
                .dynamicTypeSize(DynamicTypeSize(traits.preferredContentSizeCategory) ?? .large)
        )
        renderer.scale = screen.scale
        renderer.isOpaque = false
        return renderer.uiImage ?? UIImage()
    }
}

#Preview {
    Template00BasicView(
        data: ShareTemplateData(
            dDayItem: .preview,
            dDayText: "+116",
            dDayImage: nil
        )
    )
    .scaleEffect(0.75)
}
