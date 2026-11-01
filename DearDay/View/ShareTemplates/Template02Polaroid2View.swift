//
//  Template02Polaroid2View.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 02 — Polaroid II.
/// 가운데에 폴라로이드 두 장을 세로로 붙이고, 위에는 제목 · in · DEAR DAY, 아래에는 작은 문구 세 줄과 큼직한 디데이. 배경 없이 스티커로 공유된다.
struct Template02Polaroid2View: View {
    let data: ShareTemplateData

    static let slotCount = 2
    /// 폴라로이드 사진 칸 (정사각형)
    static let photoSize = CGSize(width: 440, height: 440)

    private let contentWidth: CGFloat = 900
    private let framePadding: CGFloat = 28
    private let chinHeight: CGFloat = 90
    /// 두 장이 똑같이 줄 서 있지 않도록 살짝씩 기울이고 비켜 놓는다.
    private let tilts: [Double] = [-1.2, 1.0]
    private let shifts: [CGFloat] = [-8, 8]
    private let ink = Color.ds(.template(.ink))

    var body: some View {
        VStack(spacing: 0) {
            topRow

            VStack(spacing: 22) {
                ForEach(0..<Self.slotCount, id: \.self) { slot in
                    polaroid(slot)
                        // 기울이기 전에 투명 여백을 둔 한 장의 이미지로 합쳐서, 사진 가장자리가
                        // 계단처럼 깨지지 않고 부드럽게 회전되게 한다.
                        .padding(4)
                        .drawingGroup()
                        .rotationEffect(.degrees(tilts[slot]))
                        .offset(x: shifts[slot])
                }
            }
            .padding(.vertical, 64)

            bottomRow
        }
        .frame(width: contentWidth)
        // 기울인 폴라로이드와 그림자가 잘리지 않게 여유를 둔다.
        .padding(24)
    }

    // MARK: - 글자

    private var topRow: some View {
        HStack(spacing: 0) {
            Text(data.title)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("in")
                .frame(width: 80)
            Text("DEAR DAY")
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .dsFont(.pretendard(28, .medium))
        .foregroundStyle(ink)
    }

    private var bottomRow: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Our story is just beginning.")
                Text("\(data.dDayTextWithPrefix) \(data.dateWord) \(data.dateText)")
                Text("memories we will cherish forever.")
            }
            .dsFont(.pretendard(19))

            Spacer()

            Text(data.dDayTextWithPrefix)
                .dsFont(.pretendard(64, .medium))
                .tracking(64 * -0.02)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .foregroundStyle(ink)
    }

    // MARK: - 폴라로이드

    private func polaroid(_ slot: Int) -> some View {
        Group {
            if let image = data.photo(forSlot: slot) {
                AdjustedSlotPhoto(
                    image: image,
                    slotSize: Self.photoSize,
                    adjustment: data.photoAdjustment(forSlot: slot),
                    grayscale: data.isPhotoGrayscale(for: .polaroid2)
                )
            } else {
                Color.ds(.template(.photoPlaceholder))
                    .frame(width: Self.photoSize.width, height: Self.photoSize.height)
                    .overlay(ShareEmptySlotLabel(data: data, slot: slot, width: Self.photoSize.width, color: ink))
            }
        }
        .shareSlotTappable(slot)
        .padding(.top, framePadding)
        .padding(.horizontal, framePadding)
        .padding(.bottom, chinHeight)
        // 그림자는 테두리 배경에만 준다 (사진에 번지지 않게).
        .background(
            Rectangle()
                .fill(Color.ds(.template(.white)))
                .shadow(color: Color.ds(.template(.black)).opacity(0.10), radius: 6, x: 0, y: 2)
        )
        .overlay(Rectangle().stroke(Color.ds(.template(.hairline)), lineWidth: 1))
    }
}

#Preview {
    Template02Polaroid2View(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.4)
}
