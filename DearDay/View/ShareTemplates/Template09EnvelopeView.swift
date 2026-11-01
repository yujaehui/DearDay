//
//  Template09EnvelopeView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 09 — 봉투 초대장. 위로 접힌 덮개가 있는 빨간 봉투가 흰 "편지" 카드를 감싼다. 스펙의 사진 두 장은
/// 한 장으로 합쳤다 — Dear Day는 디데이마다 사진을 한 장만 저장하므로 "사진이 하나뿐인 경우"가
/// 예외가 아니라 유일한 경우다 (제품 결정).
struct Template09EnvelopeView: View {
    let data: ShareTemplateData

    private let envelopeWidth: CGFloat = 700
    private let flapHeight: CGFloat = 250
    /// 봉투 몸통이 덮개 아래쪽보다 20px 위에서 시작해 두 빨간 도형이 하나의 봉투로 보인다.
    private let flapOverlap: CGFloat = 0
    /// 봉투 가장자리와 흰 카드 사이 여백 — 스펙의 `left:32`. 카드는 몸통 위쪽에서 25px 아래에 놓인다
    /// (`top:255` vs `top:230`).
    private let cardInset: CGFloat = 32
    private let cardTopInset: CGFloat = 25
    /// 스펙의 `width:636`은 콘텐츠 박스 너비라, 좌우 패딩 40px을 더하면 카드가 716이 되어 700짜리
    /// 봉투를 넘쳤다. 636을 카드의 바깥 너비로 본다.
    private var cardWidth: CGFloat { envelopeWidth - cardInset * 2 }
    private let cardHorizontalPadding: CGFloat = 40

    private let red = Color.ds(.template(.envelopeRed))

    var body: some View {
        VStack(spacing: -flapOverlap) {
            flapTriangle

            card
                .padding(.top, cardTopInset)
                .padding(.horizontal, cardInset)
                .padding(.bottom, cardInset)
                .frame(width: envelopeWidth)
                .background(red)
        }
    }

    /// 위로 솟은 덮개 — 꼭짓점은 위쪽 가운데, 밑변은 아래쪽 (스펙의 `border-bottom` 삼각형 기법).
    private var flapTriangle: some View {
        Path { path in
            path.move(to: CGPoint(x: envelopeWidth / 2, y: 0))
            path.addLine(to: CGPoint(x: envelopeWidth, y: flapHeight))
            path.addLine(to: CGPoint(x: 0, y: flapHeight))
            path.closeSubpath()
        }
        .fill(red)
        .frame(width: envelopeWidth, height: flapHeight)
    }

    private var card: some View {
        VStack(spacing: 0) {
            titleBlock

            // 디데이를 가장 크게 강조한다 (사진이 있어도 항상).
            Text(data.countLabel(countingUp: "( ELAPSED SINCE START )", upcoming: "( COUNTING DOWN )", today: "( TODAY IS THE DAY )", passed: "( SINCE THE DAY )"))
                .dsFont(.pretendard(24, .bold))
                .padding(.top, 28)
            Text(data.dDayTextWithPrefix)
                .dsFont(.pretendard(data.hasPhoto ? 140 : 180, .bold))
                .tracking(-2)
                .foregroundStyle(red)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Text("\(data.isCountingUp ? "Started" : "D-Day on") \(data.dateText)")
                .dsFont(.pretendard(26, .semibold))
                .padding(.top, 8)

            // 디데이 숫자가 반복되지 않게 감성 문구로 대신한다.
            Text("SOME DAYS STAY FOREVER")
                .dsFont(.pretendard(26, .semibold))
                .padding(.top, 20)

            if let image = data.photo {
                photoFrame(image)
                    .padding(.top, 32)
            }
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(Color.ds(.template(.ink)))
        .padding(.top, 44)
        .padding(.horizontal, cardHorizontalPadding)
        .padding(.bottom, 36)
        .frame(width: cardWidth)
        .background(Color.ds(.template(.white)))
    }

    /// 제목 / × / DEAR DAY를 한 줄씩 쌓는다.
    private var titleBlock: some View {
        VStack(spacing: 4) {
            Text(data.title.uppercased())
            Text("×")
            Text("DEAR DAY")
        }
        .dsFont(.pretendard(44, .bold))
        .lineSpacing(44 * 0.24)
    }

    private func photoFrame(_ image: UIImage) -> some View {
        let innerWidth = cardWidth - cardHorizontalPadding * 2 - 20
        return AspectFillingPhoto(image: image, specWidth: innerWidth, specHeight: 330, anchor: .width, grayscale: data.isPhotoGrayscale(for: .envelope), adjustment: data.photoAdjustment(forSlot: 0))
            .padding(10)
            .background(Color.ds(.template(.white)))
            .overlay(Rectangle().stroke(Color.ds(.template(.hairline)), lineWidth: 1))
    }
}

#Preview {
    Template09EnvelopeView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}
