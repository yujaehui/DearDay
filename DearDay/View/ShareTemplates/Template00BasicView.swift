//
//  Template00BasicView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 00 — 기본. 예전의 "상세 화면 캡처" 공유를 그대로 재현한다: 상세 화면이 보여주는 `DDayImageCardView`를
/// 카드 배경과 "Dear Day" 헤더로 감싼다. 아이폰 pt 단위(`pointWidth`)로 레이아웃한 뒤
/// `ShareTemplateKind.renderScale`로 렌더링하므로 여백·간격·폰트가 `DDayDetailView`와 똑같다.
struct Template00BasicView: View {
    let data: ShareTemplateData

    /// 레이아웃 기준이 되는 아이폰 폭 (pt)
    static let pointWidth: CGFloat = 402

    var body: some View {
        VStack {
            HStack {
                Spacer()
                Text("Dear Day")
                    .dsForeground(.textSecondary)
                    .dsFont(.headline)
            }
            .padding(.horizontal, 24)

            DDayImageCardView(
                dDayItem: data.dDayItem,
                dDayText: data.dDayText,
                dDayImage: data.photo,
                photoAdjustment: data.photoAdjustment(forSlot: 0),
                photoGrayscale: data.isPhotoGrayscale(for: .basic)
            )
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.ds(.surface))
                    .shadow(color: Color.ds(.shadow).opacity(0.5), radius: 6, x: 0, y: 3)
            )
            .padding(.horizontal)
        }
        // 카드 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(.vertical)
        .frame(width: Self.pointWidth)
        // 기기의 다크 모드나 글자 크기 설정과 관계없이 공유 이미지가 같게 나와야 한다.
        .environment(\.colorScheme, .light)
        .dynamicTypeSize(.large)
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
