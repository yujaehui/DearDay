//
//  Template10MonoSpreadView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 10 — 모노 스프레드. 회색 바탕 위의 흑백 세로 사진과 그 아래 양 끝까지 퍼진 다섯 개의 라벨.
/// 사진이 없으면 사진 자리에 큰 디데이 숫자가 들어가고 라벨 줄이 아래로 내려간다.
struct Template10MonoSpreadView: View {
    let data: ShareTemplateData

    /// 베이지 회색 스토리 배경(`ShareTemplateKind.storyBackground`) 위에 놓인다. 스펙의 흰 글자는 이 바탕에서
    /// 거의 읽히지 않아(대비 약 1.4:1) 진한 잉크색을 쓴다.
    private let ink = Color.ds(.template(.ink))
    /// 사진(또는 큰 숫자)과 라벨 줄 사이 간격 — 스펙의 0은 너무 답답했다.
    private let labelGap: CGFloat = 48

    var body: some View {
        VStack(spacing: labelGap) {
            if let image = data.photo {
                // 스펙의 560에서 키웠다 — 스토리에서 템플릿이 너무 작게 보였다.
                AspectFillingPhoto(image: image, specWidth: 760, specHeight: 1085, anchor: .width, grayscale: data.isPhotoGrayscale(for: .monoSpread), adjustment: data.photoAdjustment(forSlot: 0))
            } else {
                Text(data.dDayText)
                    .dsFont(.pretendard(360, .regular))
                    .tracking(-360 * 0.04)
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    // 숫자가 길어도(예: +22342) 줄바꿈 없이 한 줄에 맞게 줄인다.
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .padding(.horizontal, 60)
            }

            labelRow
        }
        .frame(width: 1080)
    }

    private var labelRow: some View {
        HStack(alignment: .top, spacing: 0) {
            label(lines: [data.title.uppercased()])
            Spacer()
            label(lines: [data.dDayTextWithPrefix])
            Spacer()
            label(lines: [data.dateText])
            Spacer()
            label(lines: ["DEAR DAY"])
        }
        .padding(.horizontal, 72)
        .frame(width: 1080)
    }

    private func label(lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(lines, id: \.self) { line in
                Text(line)
                    .dsFont(.pretendard(34))
                    .foregroundStyle(ink)
            }
        }
    }
}

#Preview {
    Template10MonoSpreadView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}
