//
//  Template07ReceiptView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 07 — 리시트. 위아래가 지그재그로 찢긴 흰 영수증. 옅은 회색 스토리 배경 위에 그림자로 띄운다.
/// 기념일 줄은 항상 실제(미래일 수도 있는) 날짜로 보여준다 — 50일/100일이 아직 오지 않은
/// 100일 미만 디데이에 대한 제품 결정.
struct Template07ReceiptView: View {
    let data: ShareTemplateData

    /// 스펙의 `width:840`은 콘텐츠 박스 너비라 패딩 62px을 더하면 964가 된다. 봉투 카드처럼 840을
    /// 영수증의 바깥 너비로 본다.
    private let receiptWidth: CGFloat = 840
    /// 사진과 바코드를 더 넓게 쓰려고 스펙의 62보다 좁게 잡았다.
    private let horizontalPadding: CGFloat = 44
    private var contentWidth: CGFloat { receiptWidth - horizontalPadding * 2 }
    /// 세로 사진을 전체 너비로 넣으면 영수증이 너무 길어져 스토리에서 (글자까지) 많이 줄어들었다. 그래서
    /// 사진 높이에 상한을 둔다 — 가로/정사각형 사진은 여전히 전체 너비로 들어간다.
    private let photoMaxHeight: CGFloat = 840
    /// 영수증 줄 사이 간격 (스펙의 24에서 작아진 글자에 맞춰 줄였다)
    private let rowGap: CGFloat = 16
    /// 흰 종이 + 검은 잉크
    private let paper = Color.ds(.template(.white))
    private let ink = Color.ds(.template(.ink))

    var body: some View {
        VStack(spacing: 0) {
            Text("@DEARDAY")
                .dsFont(.courierPrime(20, bold: true))

            titleRow
                .padding(.top, rowGap)

            Text("********* DEAR DAY RECORD *********")
                .dsFont(.pretendard(20))
                .padding(.top, rowGap)

            fieldsBlock
                .padding(.top, rowGap)

            Text(String(repeating: "*", count: 33))
                .dsFont(.pretendard(20))
                .padding(.top, rowGap)

            barcode(width: photoDisplayWidth ?? contentWidth)
                .padding(.top, rowGap)

            if data.hasPhoto {
                photoOrFigure
                    .padding(.top, rowGap)
            }

            milestoneList
                .padding(.top, rowGap)

            Text("********* DEAR DAY RECORD *********")
                .dsFont(.pretendard(20))
                .padding(.top, rowGap)

            Text("THANK YOU")
                .dsFont(.pretendard(22))
                .tracking(22 * 0.3)
                .padding(.top, 16)

            Text("HAVE A NICE \(data.title.uppercased()) DAY")
                .dsFont(.pretendard(20))
                .padding(.top, 8)
        }
        .multilineTextAlignment(.center)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .foregroundStyle(ink)
        .frame(width: contentWidth)
        .padding(.top, data.hasPhoto ? 56 : 70)
        .padding(.horizontal, horizontalPadding)
        .padding(.bottom, data.hasPhoto ? 62 : 84)
        .background(
            ReceiptPaperShape()
                .fill(paper)
                .shadow(color: Color.ds(.template(.black)).opacity(0.16), radius: 18, x: 0, y: 8)
        )
        // 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(24)
    }


    /// 사진이 그려지는 너비 — `AspectFillingPhoto(.fit)`과 같은 박스 맞춤 계산 — 바코드를 사진 너비에
    /// 맞추기 위함. 사진이 없으면 `nil`.
    private var photoDisplayWidth: CGFloat? {
        guard let image = data.photo else { return nil }
        let ratio = data.photoAdjustment(forSlot: 0).slotAspect(for: image)
        return ratio * min(contentWidth / ratio, photoMaxHeight)
    }

    /// 제목보다 디데이를 강조한다: 디데이를 크게, 그 아래 제목을 작게.
    private var titleRow: some View {
        VStack(spacing: 6) {
            HStack(alignment: .top, spacing: 8) {
                Text(data.dDayTextWithPrefix)
                    .dsFont(.archivoExtraBold(data.hasPhoto ? 120 : 160))
                    .tracking((data.hasPhoto ? 120 : 160) * -0.03)
                Text("®")
                    .dsFont(.pretendard(26))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.3)

            if !data.hasPhoto {
                Text(data.countLabel(countingUp: "DAYS SINCE THE FIRST DAY", upcoming: "DAYS UNTIL THE DAY", today: "TODAY IS THE DAY", passed: "DAYS SINCE THE DAY"))
                    .dsFont(.pretendard(22))
                    .tracking(22 * 0.16)
            }

            Text(data.title.uppercased())
                .dsFont(.archivoExtraBold(34))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.top, 6)
        }
    }

    private var fieldsBlock: some View {
        VStack(spacing: 22 * 0.62) {
            Text("Date: \(data.dateText) 00:00:00")
            Text("Item: Precious Memories")
            Text("Served by: Dear Day")
        }
        .dsFont(.courierPrime(22))
    }

    /// 3/6/9/4px 굵기가 반복되는 막대 44개와 5px 간격. 막대와 간격을 같은 비율로 늘려 같은 무늬로
    /// `width`(사진 너비, 사진이 없으면 콘텐츠 전체 너비)를 채운다.
    private func barcode(width: CGFloat?) -> some View {
        let widths: [CGFloat] = [3, 6, 9, 4]
        let barCount = 44
        let gap: CGFloat = 5
        let naturalWidth = (0..<barCount).reduce(0) { $0 + widths[$1 % widths.count] } + gap * CGFloat(barCount - 1)
        let scale = width.map { $0 / naturalWidth } ?? 1
        return HStack(spacing: gap * scale) {
            ForEach(0..<barCount, id: \.self) { index in
                Rectangle()
                    .fill(ink)
                    .frame(width: widths[index % widths.count] * scale, height: 120)
            }
        }
    }

    @ViewBuilder
    private var photoOrFigure: some View {
        if let image = data.photo {
            // 영수증이 허락하는 만큼 넓게, 사진 원본 비율 그대로 — 위의 바코드가 이 너비에 맞춘다.
            AspectFillingPhoto(image: image, specWidth: contentWidth, specHeight: photoMaxHeight, anchor: .fit, grayscale: data.isPhotoGrayscale(for: .receipt), adjustment: data.photoAdjustment(forSlot: 0))
        }
    }

    private var milestoneList: some View {
        VStack(spacing: 16) {
            ForEach(Array(milestoneRows.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    Text(row.label)
                    DottedLeader()
                        .stroke(style: StrokeStyle(lineWidth: 3, dash: [1, 6]))
                        .foregroundStyle(ink.opacity(0.55))
                        .frame(height: 3)
                    Text(row.value)
                }
                .dsFont(.courierPrime(24))
                .lineLimit(1)
            }
        }
    }

    private var milestoneRows: [(label: String, value: String)] {
        // D-Day 타입은 시작일부터의 기념일이 의미가 없으므로 디데이 날짜와 오늘만 보여준다.
        guard data.isCountingUp else {
            return [
                ("디데이", data.dateText),
                ("오늘", data.dDayTextWithPrefix),
                ("다음 이야기", "To be continued"),
            ]
        }
        let all: [(label: String, value: String)] = [
            ("첫 날", data.dateText),
            ("7일", ShareTemplateData.formattedDate(data.milestoneDate(daysSinceStart: 7))),
            ("30일", ShareTemplateData.formattedDate(data.milestoneDate(daysSinceStart: 30))),
            ("50일", ShareTemplateData.formattedDate(data.milestoneDate(daysSinceStart: 50))),
            ("100일", ShareTemplateData.formattedDate(data.milestoneDate(daysSinceStart: 100))),
            ("오늘", data.dDayTextWithPrefix),
            ("1주년", ShareTemplateData.formattedDate(data.oneYearAnniversaryDate())),
            ("다음 이야기", "To be continued"),
        ]
        return data.hasPhoto ? Array(all.prefix(6)) : all
    }
}

#Preview {
    Template07ReceiptView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}

/// 위아래가 지그재그로 찢긴 영수증 종이
private struct ReceiptPaperShape: Shape {
    var toothWidth: CGFloat = 28
    var toothDepth: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let count = max(Int((rect.width / toothWidth).rounded()), 1)
        let step = rect.width / CGFloat(count)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + toothDepth))
        for index in 0..<count {
            let x = rect.minX + step * CGFloat(index)
            path.addLine(to: CGPoint(x: x + step / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: x + step, y: rect.minY + toothDepth))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - toothDepth))
        for index in (0..<count).reversed() {
            let x = rect.minX + step * CGFloat(index)
            path.addLine(to: CGPoint(x: x + step / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY - toothDepth))
        }
        path.closeSubpath()
        return path
    }
}
