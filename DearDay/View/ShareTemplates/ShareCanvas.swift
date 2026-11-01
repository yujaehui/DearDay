//
//  ShareCanvas.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI
import CoreImage

/// 디자인 스펙이 그려진 1080x1920 스토리 프레임. 템플릿은 더 이상 이 프레임을 채우지 않고 자기 콘텐츠만
/// 원래 크기로 그리지만(투명 스티커로 공유), 스펙의 px 값과 시트 미리보기는 여전히 이 프레임을 기준으로 한다.
enum ShareCanvas {
    static let size = CGSize(width: 1080, height: 1920)
    static let width: CGFloat = size.width
    static let height: CGFloat = size.height
    /// 공유 이미지는 스펙의 1080px 프레임의 2배로 렌더링한다. 인스타그램은 3배 아이폰(약 1290px 폭)에서나
    /// 핀치할 때 스티커를 키우는데, 1배로는 얇은 글자가 흐릿하게 나왔다.
    static let outputScale: CGFloat = 2
    /// 모든 템플릿 콘텐츠를 이 박스에 맞게 키우거나 줄여 스토리 가운데에 둔다. 원래 크기가 제각각인
    /// 템플릿도 비슷한 크기로 보이게 하기 위함이다. 인스타그램 스토리 UI가 가리는 위아래 150px은 피한다.
    static let contentBox = CGSize(width: 860, height: 1520)

    /// 크기가 `size`(캔버스 px)인 콘텐츠를 `box`에 맞추는 배율
    static func fitScale(forContentSize size: CGSize, in box: CGSize = contentBox) -> CGFloat {
        guard size.width > 0, size.height > 0 else { return 1 }
        return min(box.width / size.width, box.height / size.height)
    }
}

extension CGRect {
    var center: CGPoint { CGPoint(x: midX, y: midY) }
}

extension View {
    /// `ZStack(alignment: .topLeading)` 안에서 이 뷰의 왼쪽 위 모서리를 (x, y)에 둔다.
    /// 스펙의 `left:X, top:Y` 절대 위치 박스를 그대로 옮긴 것.
    func absolutePosition(x: CGFloat = 0, y: CGFloat = 0) -> some View {
        self.padding(.leading, x).padding(.top, y)
    }
}

/// 사진 스펙 박스에서 어느 쪽(가로/세로)을 고정하고, 다른 쪽을 사진 비율에 맞춰 늘릴지
enum PhotoAnchor {
    case width, height
    /// 어느 쪽도 고정하지 않고, 비율을 유지한 채 스펙 박스 안에 맞춘다.
    case fit
}

/// Displays `photo` at its own aspect ratio instead of the spec's placeholder box — "사진은 원본
/// 비율 유지, 프레임이 사진에 맞춰 늘어남". `anchor` picks which spec dimension is treated as fixed.
struct AspectFillingPhoto: View {
    let image: UIImage
    let specWidth: CGFloat
    let specHeight: CGFloat
    var anchor: PhotoAnchor = .width
    var grayscale: Bool = false
    /// 이 사진의 확대/위치와 칸 번호 (미리보기에서 탭해 편집하기 위함)
    var adjustment = PhotoAdjustment()
    var slot = 0

    private var resolvedSize: CGSize {
        let ratio = adjustment.slotAspect(for: image)
        switch anchor {
        case .width:
            return CGSize(width: specWidth, height: specWidth / ratio)
        case .height:
            return CGSize(width: specHeight * ratio, height: specHeight)
        case .fit:
            let scale = min(specWidth / ratio, specHeight)
            return CGSize(width: ratio * scale, height: scale)
        }
    }

    var body: some View {
        AdjustedSlotPhoto(image: image, slotSize: resolvedSize, adjustment: adjustment, grayscale: grayscale)
            .shareSlotTappable(slot)
    }
}

extension UIImage {
    private static let grayscaleCache = NSCache<UIImage, UIImage>()
    private static let ciContext = CIContext()

    /// 픽셀에 흑백을 직접 적용한 사본. SwiftUI의 `.saturation(0)`은 화면 미리보기에는 보이지만
    /// `ImageRenderer`가 무시해서 공유 스티커가 컬러로 나왔다.
    func grayscaled() -> UIImage {
        if let cached = Self.grayscaleCache.object(forKey: self) { return cached }
        guard let input = CIImage(image: self),
              let filter = CIFilter(name: "CIColorControls") else { return self }
        filter.setValue(input, forKey: kCIInputImageKey)
        filter.setValue(0, forKey: kCIInputSaturationKey)
        guard let output = filter.outputImage,
              let cgImage = Self.ciContext.createCGImage(output, from: output.extent) else { return self }
        let result = UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
        Self.grayscaleCache.setObject(result, forKey: self)
        return result
    }

    private static let backdropCache = NSCache<UIImage, UIImage>()

    /// 반투명 유리 배경용으로 작게 만들어 강하게 흐린 사본. `grayscaled()`와 같은 이유로 픽셀에 직접
    /// 적용한다 — `ImageRenderer`가 SwiftUI의 `.blur`를 무시한다.
    func blurredBackdrop() -> UIImage {
        if let cached = Self.backdropCache.object(forKey: self) { return cached }
        guard let input = CIImage(image: self),
              let filter = CIFilter(name: "CIGaussianBlur") else { return self }
        // 약 300px 사본을 흐린다: 훨씬 가볍고, 어차피 결과는 부드러워야 한다.
        let downscale = min(1, 300 / max(input.extent.width, input.extent.height))
        let small = input.transformed(by: CGAffineTransform(scaleX: downscale, y: downscale))
        filter.setValue(small.clampedToExtent(), forKey: kCIInputImageKey)
        filter.setValue(24, forKey: kCIInputRadiusKey)
        guard let output = filter.outputImage?.cropped(to: small.extent),
              let cgImage = Self.ciContext.createCGImage(output, from: small.extent) else { return self }
        let result = UIImage(cgImage: cgImage, scale: 1, orientation: imageOrientation)
        Self.backdropCache.setObject(result, forKey: self)
        return result
    }
}

/// 가로 점선 리더 (리시트 템플릿의 라벨 ... 값 줄)
struct DottedLeader: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// 사진이 없는 칸에 채우는 글자. 03 포토 부스에서 쓰던 구성을 여러 장짜리 템플릿이 함께 쓴다.
/// 칸 번호마다 다른 내용을 넣어 빈 칸이 이어져도 단조롭지 않게 한다.
/// - 1번: 디데이 숫자
/// - 2번: 날짜 + DAY ONE / THE DAY
/// - 3번: forever + AND ALWAYS
/// - 4번: with love + DEAR DAY
///
/// 글자 크기는 03의 칸 너비(568) 기준이며, `width`에 비례해 줄거나 커진다.
struct ShareEmptySlotLabel: View {
    let data: ShareTemplateData
    let slot: Int
    let width: CGFloat
    var color: Color = Color.ds(.template(.ink))
    var font: (CGFloat) -> DSFont = { .pretendard($0) }

    private var scale: CGFloat { width / 568 }

    var body: some View {
        Group {
            switch slot {
            case 0:
                Text(data.dDayText)
                    .dsFont(font(120 * scale))
            case 1:
                pair(data.dateText, size: 56, caption: data.isCountingUp ? "DAY ONE" : "THE DAY")
            case 2:
                pair("forever", size: 72, caption: "AND ALWAYS")
            default:
                pair("with love", size: 72, caption: "DEAR DAY")
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .padding(.horizontal, 16 * scale)
        .foregroundStyle(color)
    }

    private func pair(_ text: String, size: CGFloat, caption: String) -> some View {
        VStack(spacing: 12 * scale) {
            Text(text)
                .dsFont(font(size * scale))
            Text(caption)
                .dsFont(font(20 * scale))
                .tracking(20 * scale * 0.22)
        }
    }
}
