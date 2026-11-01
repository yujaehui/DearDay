//
//  Template01PolaroidView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 01 — 폴라로이드. 큰 제목 아래 테이프로 붙인, 살짝 기울어진 폴라로이드.
/// 사진이 없으면 폴라로이드가 큰 일수를 담은 빈 카드가 된다.
struct Template01PolaroidView: View {
    let data: ShareTemplateData

    /// 스펙의 520에서 1.3배 키웠다. 테두리, 캡션, 빈 칸, 테이프도 같은 비율로 커진다.
    private let polaroidWidth: CGFloat = 680
    private let framePadding: CGFloat = 32
    private let chinHeight: CGFloat = 144
    private let photoSpecHeight: CGFloat = 810

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleBlock
            polaroid
                // 기울이기 전에 한 장의 이미지로 합쳐 사진 가장자리가 계단처럼 깨지지 않게 한다.
                .padding(4)
                .drawingGroup()
                .rotationEffect(.degrees(-1.2))
                .padding(.top, 56)
                .frame(maxWidth: .infinity)
            footerRow
                .padding(.top, 56)
        }
        .padding(.horizontal, 60)
        .frame(width: ShareCanvas.width)
    }

    /// "Dear. {제목}" — 인사말을 제목과 같은 크기로
    private var titleBlock: some View {
        Text("Dear. \(data.title)")
            .dsFont(.omiri(100))
            // 오미리는 굵기가 하나뿐이라 겹쳐 그려 굵게 한다.
            .dsFauxBold(2)
            .foregroundStyle(Color.ds(.template(.inkDeep)))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.4)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private var polaroid: some View {
        VStack(spacing: 0) {
            photoOrPlaceholder
        }
        .padding(.top, framePadding)
        .padding(.horizontal, framePadding)
        .padding(.bottom, chinHeight)
        // 그림자는 테두리 배경에만 준다 — 스택 전체에 주면 안쪽 사진/일수 글자에도 그림자가 졌다.
        .background(
            Rectangle()
                .fill(Color.ds(.template(.white)))
                .shadow(color: Color.ds(.template(.black)).opacity(0.14), radius: 26, x: 0, y: 10)
        )
        .frame(width: polaroidWidth)
        // 폴라로이드 아래 여백에 손글씨로 적은 디데이 (오른쪽 정렬)
        .overlay(alignment: .bottomTrailing) {
            if data.hasPhoto {
                Text(data.dDayTextWithPrefix)
                    .dsFont(.omiri(72))
                    .dsFauxBold(1.6)
                    .foregroundStyle(Color.ds(.template(.inkDeep)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(.trailing, framePadding + 8)
                    .padding(.bottom, 30)
            }
        }
        .overlay(alignment: .top) {
            maskingTapes
                .offset(y: -26)
        }
    }

    @ViewBuilder
    private var photoOrPlaceholder: some View {
        let innerWidth = polaroidWidth - framePadding * 2
        if let image = data.photo {
            AspectFillingPhoto(image: image, specWidth: innerWidth, specHeight: photoSpecHeight, anchor: .width, grayscale: data.isPhotoGrayscale(for: .polaroid), adjustment: data.photoAdjustment(forSlot: 0))
        } else {
            VStack(spacing: 12) {
                Text(String(data.dayCount))
                    .dsFont(.pretendard(260))
                    // 숫자가 길어도(예: 22342) 줄바꿈 없이 한 줄에 맞게 줄인다.
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .padding(.horizontal, 24)
                Text("DAYS")
                    .dsFont(.pretendard(30))
                    .tracking(30 * 0.2)
            }
            .foregroundStyle(Color.ds(.template(.inkDeep)))
            .frame(width: innerWidth, height: photoSpecHeight)
            .overlay(Rectangle().stroke(Color.ds(.template(.hairline)), lineWidth: 1))
        }
    }

    /// 위쪽 가운데에 붙인 마스킹 테이프 한 줄 (스펙의 양옆 두 줄은 뺐다). 참고 HTML의 "와시 테이프"를
    /// 회전한 그라데이션으로 대략 재현한다.
    private var maskingTapes: some View {
        tapeStrip(width: 195, height: 64, rotation: 3, opacity: 0.74)
            .frame(maxWidth: .infinity)
    }

    private func tapeStrip(width: CGFloat, height: CGFloat, rotation: Double, opacity: Double) -> some View {
        LinearGradient(
            colors: [Color.ds(.template(.tapeBlue)).opacity(opacity), Color.ds(.template(.tapeBlue)).opacity(opacity * 0.7)],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: width, height: height)
        .rotationEffect(.degrees(rotation))
    }

    private var footerRow: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text("\(data.title.uppercased()) · Dear Day story")
                Text("Little moments, kept forever")
            }
            .dsFont(.pretendard(34))

            Spacer()

            Text(data.dateText)
                .dsFont(.pretendard(34))
        }
        .foregroundStyle(Color.ds(.template(.inkDeep)))
    }
}

#Preview {
    Template01PolaroidView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}
