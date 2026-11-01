//
//  Template03PhotoBoothView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 03 — 포토 부스. 스펙의 포스터 두 장을 인생네컷 같은 스트립 한 장으로 합쳤다: 위쪽에 글자 간격을 벌린
/// 제목, 흑백 사진 세 컷, 아래쪽에 글자 간격을 벌린 디데이 숫자, 그리고 3단 푸터. 세 컷 모두 기본은
/// 디데이 사진이고, 공유 시트에서 컷마다 바꿀 수 있다 (`ShareTemplateData.photoOverrides`).
struct Template03PhotoBoothView: View {
    let data: ShareTemplateData

    static let slotCount = 3
    private static let posterWidth: CGFloat = 640
    private static let paddingH: CGFloat = 36
    static let slotSize = CGSize(width: posterWidth - paddingH * 2, height: 400)

    private let paddingV: CGFloat = 40
    private let slotGap: CGFloat = 14
    private let ink = Color.ds(.template(.ink))


    var body: some View {
        VStack(spacing: 0) {
            letterSpreadRow(data.title.isEmpty ? " " : data.title)

            VStack(spacing: slotGap) {
                ForEach(0..<Self.slotCount, id: \.self) { index in
                    slot(index)
                }
            }
            .padding(.top, 28)

            letterSpreadRow(data.dDayTextWithPrefix)
                .padding(.top, 28)

            footerRow
                .padding(.top, 32)
        }
        .padding(.vertical, paddingV)
        .padding(.horizontal, Self.paddingH)
        .frame(width: Self.posterWidth)
        .background(
            Rectangle()
                .fill(Color.ds(.template(.posterPaper)))
                // 00 카드와 같은 부드러운 그림자 (00의 6pt / y 3pt를 캔버스 px로 환산)
                .shadow(color: Color.ds(.template(.cardShadow)).opacity(0.5), radius: 16, x: 0, y: 8)
        )
        // 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(32)
    }

    // MARK: - 사진 칸

    /// 스트립의 한 컷. 다른 템플릿과 달리 사진을 칸에 맞춰 자른다 (인생네컷 프레임처럼) — 모든 컷의 크기가
    /// 같아야 스트립처럼 보인다. 컷마다 확대/위치를 조정할 수 있고(`ShareTemplateData.photoAdjustments`),
    /// 시트 미리보기에서 탭하면 편집기가 열린다.
    private func slot(_ index: Int) -> some View {
        Group {
            if let image = data.photo(forSlot: index) {
                AdjustedSlotPhoto(image: image, slotSize: Self.slotSize, adjustment: data.photoAdjustment(forSlot: index), grayscale: data.isPhotoGrayscale(for: .photoBooth))
            } else {
                Rectangle()
                    .strokeBorder(Color.ds(.template(.posterPlaceholderLine)), lineWidth: 1)
                    .frame(width: Self.slotSize.width, height: Self.slotSize.height)
                    .overlay(ShareEmptySlotLabel(data: data, slot: index, width: Self.slotSize.width, color: ink))
            }
        }
        .shareSlotTappable(index)
    }

    // MARK: - 텍스트 줄

    /// 글자를 한 자씩 양 끝까지 벌려 놓는다. 글자가 많아 한 줄에 다 들어가지 않으면(예전에는 글자가
    /// 겹치거나 뭉개졌다) 벌리지 않은 한 줄로 바꾸고, 그래도 넘치면 뒤를 "…"로 줄인다.
    private func letterSpreadRow(_ text: String) -> some View {
        let characters = Array(text).map(String.init)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                ForEach(characters.indices, id: \.self) { index in
                    Text(characters[index])
                        .fixedSize()
                    if index != characters.count - 1 {
                        Spacer(minLength: 8)
                    }
                }
            }

            // 다 들어가지 않으면 글자를 줄이지 않고 뒤를 "…"로 줄인다 (00 기본 템플릿처럼).
            Text(text)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .dsFont(.pretendard(40))
        .foregroundStyle(ink)
    }

    /// 스펙의 13px 푸터는 휴대폰 스토리에서 읽기 어려워 20px로 키웠다.
    private var footerRow: some View {
        HStack(alignment: .top, spacing: 0) {
            footerColumn(top: data.title, bottom: "Dear Day story")
            Spacer(minLength: 0)
            footerColumn(top: data.dateWord, bottom: data.dateText)
            Spacer(minLength: 0)
            footerColumn(top: "with love", bottom: "always", alignment: .trailing)
        }
    }

    private func footerColumn(top: String, bottom: String, alignment: HorizontalAlignment = .leading) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(top)
            Text(bottom)
        }
        .dsFont(.pretendard(20))
        .lineSpacing(20 * 0.5)
        .foregroundStyle(Color.ds(.template(.posterFooter)))
    }
}

#Preview {
    Template03PhotoBoothView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.4)
}
