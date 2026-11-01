//
//  Template12LocketView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 12 — 로켓. 펼친 하트 로켓 목걸이의 두 칸에 사진을 넣는다. 위에 디데이 제목, 로켓 위에 빨간 붓글씨
/// "Dear" / 디데이, 아래에 날짜(시작일 또는 디데이)와 작은 "Dear Day". 제목·날짜·Dear Day는 국민대학교 성곡 세리프.
///
/// 로켓 이미지(`locket_frame`)는 바깥 배경과 두 하트 안쪽을 투명하게 처리했고, 각 하트 안쪽 모양은
/// 마스크 이미지(`locket_mask_left` / `_right`)로 따로 두었다. 사진을 마스크로 잘라 로켓 아래에 깔면
/// 하트 칸 안에서만 사진이 보인다. 모든 좌표는 원본 로켓 이미지(687x550) 기준이다.
struct Template12LocketView: View {
    let data: ShareTemplateData

    static let slotCount = 2

    /// 원본 로켓 이미지 크기
    private static let sourceSize = CGSize(width: 687, height: 550)
    /// 하트 칸 영역 (원본 기준). 두 칸 모두 정사각형으로 잡고, 실제 모양은 마스크가 정한다.
    private static let slotRects = [
        CGRect(x: 58, y: 236, width: 262, height: 262),
        CGRect(x: 361, y: 127, width: 288, height: 288),
    ]

    private let locketWidth: CGFloat = 960
    private var scale: CGFloat { locketWidth / Self.sourceSize.width }
    private var locketSize: CGSize {
        CGSize(width: locketWidth, height: Self.sourceSize.height * scale)
    }

    private let red = Color.ds(.template(.locketRed))
    private let gray = Color.ds(.template(.locketGray))

    var body: some View {
        VStack(spacing: 0) {
            Text(data.title)
                .dsFont(.sungkokSerif(60))
                .foregroundStyle(gray)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)
                // 긴 제목이 화면 끝까지 붙지 않도록 양옆 여백
                .padding(.horizontal, 80)

            locket
                .padding(.top, 150)

            Text(data.dateText)
                .dsFont(.sungkokSerif(44))
                .foregroundStyle(gray)
                .padding(.top, 170)

            Text("Dear Day")
                .dsFont(.sungkokSerif(24))
                .tracking(24 * 0.26)
                .foregroundStyle(gray)
                .padding(.top, 20)
        }
        .frame(width: 1000)
    }

    // MARK: - 로켓

    private var locket: some View {
        ZStack(alignment: .topLeading) {
            ForEach(0..<Self.slotCount, id: \.self) { slot in
                slotPhoto(slot)
            }

            Image("locket_frame")
                .resizable()
                .frame(width: locketSize.width, height: locketSize.height)
                .allowsHitTesting(false)

            // 붓글씨는 로켓 위에 겹쳐 쓴다.
            script("Dear", size: 130)
                .rotationEffect(.degrees(-8))
                .position(x: 150 * scale, y: 235 * scale)
            // 붓글씨의 D 꼬리가 "+"를 덮어 "DH"처럼 보이므로, D와 나머지를 떼어 쓴다.
            dDayScript
                .rotationEffect(.degrees(-8))
                .position(x: 530 * scale, y: 460 * scale)
        }
        .frame(width: locketSize.width, height: locketSize.height, alignment: .topLeading)
    }

    /// 하트 칸 하나. 사진을 칸 영역에 채운 뒤, 하트 안쪽 모양 마스크로 잘라낸다.
    private func slotPhoto(_ slot: Int) -> some View {
        let rect = Self.slotRects[slot]
        let slotSize = CGSize(width: rect.width * scale, height: rect.height * scale)
        let mask = slot == 0 ? "locket_mask_left" : "locket_mask_right"

        return Group {
            if let image = data.photo(forSlot: slot) {
                AdjustedSlotPhoto(
                    image: image,
                    slotSize: slotSize,
                    adjustment: data.photoAdjustment(forSlot: slot),
                    grayscale: data.isPhotoGrayscale(for: .locket)
                )
            } else {
                Color.ds(.template(.photoPlaceholder))
                    .frame(width: slotSize.width, height: slotSize.height)
            }
        }
        .shareSlotTappable(slot)
        .absolutePosition(x: rect.minX * scale, y: rect.minY * scale)
        .frame(width: locketSize.width, height: locketSize.height, alignment: .topLeading)
        .mask {
            Image(mask)
                .resizable()
                .frame(width: locketSize.width, height: locketSize.height)
        }
    }

    /// "D" + 디데이 숫자. 디데이 텍스트가 "D-DAY"처럼 이미 D로 시작하면 그대로 쓴다.
    /// 숫자가 길어질수록(+1000, +10000 …) 글자를 줄여 오른쪽 끝이 잘리지 않게 한다.
    @ViewBuilder
    private var dDayScript: some View {
        let size = dDayFontSize
        if data.dDayText.hasPrefix("D") {
            script(data.dDayText, size: size)
        } else {
            // 공백이 붙은 글자끼리라 간격은 음수로 당긴다.
            HStack(alignment: .firstTextBaseline, spacing: -size * 0.72) {
                script("D", size: size)
                script(data.dDayText, size: size)
            }
        }
    }

    /// 4글자("+116")까지는 120, 그보다 길면 글자 수에 반비례해 줄인다.
    private var dDayFontSize: CGFloat {
        let length = max(data.dDayText.count, 4)
        return 120 * 4 / CGFloat(length)
    }

    /// 붓글씨 서체는 획이 글자 폭 밖으로 크게 삐져나와(특히 D의 꼬리) 양 끝이 잘려 보이므로, 앞뒤에
    /// 공백을 붙여 그릴 영역을 넓힌다.
    private func script(_ text: String, size: CGFloat = 130) -> some View {
        Text("\u{00A0}\u{00A0}\(text)\u{00A0}\u{00A0}")
            .dsFont(.mrDafoe(size))
            .foregroundStyle(red)
            .fixedSize()
            .allowsHitTesting(false)
    }
}

#Preview {
    Template12LocketView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.3)
}
