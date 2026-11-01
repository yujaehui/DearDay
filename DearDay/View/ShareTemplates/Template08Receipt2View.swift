//
//  Template08Receipt2View.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 08 — 리시트 II. 아이돌 포토 카드처럼 사진, 굵은 제목, 작은 정보 세 줄, 큼직한 "DEAR DAY"와
/// 바코드가 세로로 놓인 흰 카드 한 장.
struct Template08Receipt2View: View {
    let data: ShareTemplateData

    /// 사진 너비 — 아래 글자들과 좌우 여백이 같도록 카드 안쪽 너비에 맞춘다. 높이는 사진(또는 고른
    /// 자르기 비율)의 비율대로 정해진다.
    static let photoWidth: CGFloat = 560
    /// 사진이 없을 때 보여주는 빈 칸
    private let placeholderSize = CGSize(width: 560, height: 420)

    private let cardWidth: CGFloat = 640
    private let ink = Color.ds(.template(.ink))

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            photo

            Text(data.title.uppercased())
                .dsFont(.archivoExtraBold(46))
                .tracking(46 * 0.02)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 30)

            VStack(alignment: .leading, spacing: 4) {
                field(data.dateWord, data.dateText)
                field("mood", "with love")
                field("from", "Dear Day")
            }
            .padding(.top, 14)

            // DEAR DAY 대신 디데이를 크게 강조한다.
            Text(data.dDayTextWithPrefix)
                .dsFont(.archivoExtraBold(86))
                .tracking(86 * -0.01)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.top, 30)

            Rectangle()
                .fill(ink)
                .frame(height: 3)
                .padding(.top, 6)

            barcode
                .padding(.top, 18)
        }
        .foregroundStyle(ink)
        .padding(.top, 40)
        .padding(.horizontal, 40)
        .padding(.bottom, 48)
        .frame(width: cardWidth, alignment: .leading)
        .background(
            Rectangle()
                .fill(Color.ds(.template(.white)))
                .shadow(color: Color.ds(.template(.black)).opacity(0.12), radius: 18, x: 0, y: 8)
        )
        // 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(32)
    }

    private var photo: some View {
        Group {
            if let image = data.photo {
                AspectFillingPhoto(
                    image: image,
                    specWidth: Self.photoWidth,
                    specHeight: Self.photoWidth,
                    anchor: .width,
                    grayscale: data.isPhotoGrayscale(for: .receipt2),
                    adjustment: data.photoAdjustment(forSlot: 0)
                )
            } else {
                Color.ds(.template(.photoPlaceholder))
                    .frame(width: placeholderSize.width, height: placeholderSize.height)
                    .overlay(
                        Text(data.dDayTextWithPrefix)
                            .dsFont(.archivoExtraBold(96))
                            .foregroundStyle(ink.opacity(0.85))
                    )
            }
        }
        .shareSlotTappable(0)
    }

    private func field(_ label: String, _ value: String) -> some View {
        HStack(spacing: 14) {
            Text(label)
                .frame(width: 84, alignment: .leading)
            Text(value)
        }
        .dsFont(.courierPrime(22))
    }

    /// 굵기가 다른 막대 반복으로 만든 장식용 바코드
    private var barcode: some View {
        let widths: [CGFloat] = [3, 6, 2, 9, 4, 2, 5]
        let barCount = 46
        let gap: CGFloat = 4
        let natural = (0..<barCount).reduce(0) { $0 + widths[$1 % widths.count] } + gap * CGFloat(barCount - 1)
        let scale = (cardWidth - 80) / natural
        return HStack(spacing: gap * scale) {
            ForEach(0..<barCount, id: \.self) { index in
                Rectangle()
                    .fill(ink)
                    .frame(width: widths[index % widths.count] * scale, height: 86)
            }
        }
    }
}

#Preview {
    Template08Receipt2View(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.4)
}
