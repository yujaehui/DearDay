//
//  ShareDDayImageCardView.swift
//  DearDay
//
//  Created by Jaehui Yu on 12/26/24.
//

import SwiftUI

/// 인스타그램 스토리로 공유하는 카드 (상세 화면 카드 + "Dear Day" 헤더)
struct ShareDDayImageCardView: View {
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

extension View {
    /// 기기 화면 크기·배율로, 기기의 다크 모드와 글자 크기 설정을 그대로 따라 캡처한다.
    /// 예전처럼 화면에 붙지 않은 `UIHostingController`를 `drawHierarchy`로 그리면 최신 iOS에서 빈 이미지가
    /// 나와서 `ImageRenderer`로 그린다.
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
