//
//  Template04PhotoBooth2View.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 04 — PhotoBooth II.
/// 즉석 사진기 인화지처럼 흰 카드에 둥근 모서리 사진 네 컷을 2x2로 놓고, 각 컷 왼쪽에 "▼ 번호", 오른쪽에 세로로 쓴 "DEAR DAY", 맨 아래 제목과 디데이.
struct Template04PhotoBooth2View: View {
    let data: ShareTemplateData

    static let slotCount = 4
    /// 한 컷의 사진 크기 (세로로 긴 비율)
    static let photoSize = CGSize(width: 310, height: 400)

    private let sideWidth: CGFloat = 34
    private let ink = Color.ds(.template(.ink))

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 18) {
                column(slots: [0, 2])
                column(slots: [1, 3])
            }

            HStack(alignment: .lastTextBaseline, spacing: 18) {
                Text(data.title)
                    .dsFont(.pretendard(44, .bold))
                    .tracking(44 * -0.01)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(data.dDayTextWithPrefix)
                    .dsFont(.pretendard(44, .bold))
                    .tracking(44 * -0.01)
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(ink)
            // 사진 아래 여백을 조금 넉넉히 두어 인화지처럼 아래가 길게 보이게 한다.
            .padding(.top, 64)
        }
        .padding(.top, 52)
        .padding(.horizontal, 36)
        .padding(.bottom, 64)
        .background(
            Rectangle()
                .fill(Color.ds(.template(.white)))
                .shadow(color: Color.ds(.template(.black)).opacity(0.12), radius: 18, x: 0, y: 8)
        )
        // 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(32)
    }

    private func column(slots: [Int]) -> some View {
        VStack(spacing: 22) {
            ForEach(slots, id: \.self) { slot in
                cell(slot)
            }
        }
    }

    /// 한 컷: 왼쪽 표시 · 사진 · 오른쪽 세로 글자
    private func cell(_ slot: Int) -> some View {
        HStack(alignment: .top, spacing: 6) {
            VStack(spacing: 2) {
                Image(systemName: "arrowtriangle.down.fill")
                    .dsFont(.pretendard(14))
                Text(String(format: "%02d", slot + 1))
                    .dsFont(.pretendard(18, .bold))
            }
            .foregroundStyle(ink)
            .frame(width: sideWidth)
            .padding(.top, 24)

            photo(slot)

            sideCaption
                .frame(width: sideWidth, height: Self.photoSize.height, alignment: .top)
        }
    }

    /// 세로로 돌려 쓴 "DEAR DAY"
    private var sideCaption: some View {
        Text("DEAR DAY")
            .dsFont(.pretendard(17, .bold))
            .tracking(17 * 0.08)
            .lineLimit(1)
            .fixedSize()
            .rotationEffect(.degrees(90))
            .frame(width: sideWidth, height: 200, alignment: .center)
            .foregroundStyle(ink)
    }

    private func photo(_ slot: Int) -> some View {
        Group {
            if let image = data.photo(forSlot: slot) {
                AdjustedSlotPhoto(
                    image: image,
                    slotSize: Self.photoSize,
                    adjustment: data.photoAdjustment(forSlot: slot),
                    grayscale: data.isPhotoGrayscale(for: .photoBooth2)
                )
            } else {
                Color.ds(.template(.photoPlaceholder))
                    .frame(width: Self.photoSize.width, height: Self.photoSize.height)
                    .overlay(ShareEmptySlotLabel(data: data, slot: slot, width: Self.photoSize.width, color: ink))
            }
        }
        //.clipShape(RoundedRectangle(cornerRadius: 0, style: .continuous))
        .shareSlotTappable(slot)
    }
}

#Preview {
    Template04PhotoBooth2View(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.4)
}
