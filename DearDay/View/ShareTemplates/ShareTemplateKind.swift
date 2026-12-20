//
//  ShareTemplateKind.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 공유 템플릿 목록. `rawValue`는 선택 칩에 보이는 번호(00, 01, …)이기도 해서, 비슷한 템플릿끼리
/// 모이도록 순서를 정한다.
enum ShareTemplateKind: Int, CaseIterable, Identifiable {
    case basic = 0
    case polaroid = 1
    case polaroid2 = 2
    case photoBooth = 3
    case photoBooth2 = 4
    case calendar = 5
    case calendar2 = 6
    case receipt = 7
    case receipt2 = 8
    case envelope = 9
    case monoSpread = 10
    case heart = 11
    case locket = 12
    case nowPlaying = 13

    var id: Int { rawValue }

    var chipTitle: String { String(format: "%02d", rawValue) }

    /// 템플릿별 설정을 한곳에 모은 값. 새 템플릿을 추가할 때는 여기 한 칸과 `view(data:)`만 채우면 된다.
    var spec: ShareTemplateSpec {
        switch self {
        case .basic:
            // 00은 상세 화면과 맞추기 위해 아이폰 pt 단위로 레이아웃한 뒤 키운다.
            // 예전 공유처럼 카드가 스토리 폭을 꽉 채우도록 박스를 캔버스 전체로 둔다 (`Template00BasicView.snapshot`).
            return ShareTemplateSpec(
                name: "BASIC", contentBox: ShareCanvas.size,
                renderScale: ShareCanvas.width / Template00BasicView.pointWidth
            )
        case .polaroid:
            // 비율은 그대로 두고 조금만 키운다.
            return ShareTemplateSpec(name: "POLAROID", contentBox: CGSize(width: 1000, height: 1700))
        case .polaroid2:
            return ShareTemplateSpec(
                name: "POLAROID II", contentBox: .large,
                photoSlotCount: Template02Polaroid2View.slotCount, fixedPhotoAspect: 1
            )
        case .photoBooth:
            return ShareTemplateSpec(
                name: "PHOTO BOOTH",
                photoSlotCount: Template03PhotoBoothView.slotCount,
                fixedPhotoAspect: Template03PhotoBoothView.slotSize.aspect,
                photoIsGrayscale: true
            )
        case .photoBooth2:
            return ShareTemplateSpec(
                name: "PHOTO BOOTH II", storyBackground: .cardGround, contentBox: .large,
                photoSlotCount: Template04PhotoBooth2View.slotCount,
                fixedPhotoAspect: Template04PhotoBooth2View.photoSize.aspect,
                photoIsGrayscale: true
            )
        case .calendar:
            return ShareTemplateSpec(name: "CALENDAR", contentBox: .large)
        case .calendar2:
            return ShareTemplateSpec(
                name: "CALENDAR II", storyBackground: .cardGround, contentBox: .large,
                defaultPhotoAspectRatio: CGSize(width: 4, height: 3)
            )
        case .receipt:
            return ShareTemplateSpec(
                name: "RECEIPT", storyBackground: .cardGround, contentBox: .large,
                defaultPhotoAspectRatio: CGSize(width: 4, height: 3)
            )
        case .receipt2:
            return ShareTemplateSpec(name: "RECEIPT II", storyBackground: .cardGround)
        case .envelope:
            return ShareTemplateSpec(name: "ENVELOPE INVITATION", defaultPhotoAspectRatio: CGSize(width: 4, height: 3))
        case .monoSpread:
            return ShareTemplateSpec(name: "MONO SPREAD", storyBackground: .monoGround, contentBox: .large, photoIsGrayscale: true)
        case .heart:
            return ShareTemplateSpec(
                name: "HEART POSTER",
                fixedPhotoAspect: Template11HeartView.heartSize.aspect,
                photoIsGrayscale: true
            )
        case .locket:
            // 비율은 그대로 두고 스토리 폭을 거의 다 쓰도록 더 키운다.
            return ShareTemplateSpec(
                name: "LOCKET", contentBox: CGSize(width: 1080, height: 1900),
                photoSlotCount: Template12LocketView.slotCount, fixedPhotoAspect: 1, photoIsGrayscale: true
            )
        case .nowPlaying:
            // 공통 박스와 큰 박스의 중간 — 1800 높이에서는 카드가 너무 커 보였다.
            return ShareTemplateSpec(
                name: "NOW PLAYING", storyBackground: .nowPlayingGround, contentBox: CGSize(width: 1000, height: 1660),
                fixedPhotoAspect: Template13NowPlayingView.artworkSize.aspect
            )
        }
    }

    var englishName: String { spec.name }
    /// 유료 템플릿인지 — 00 Basic만 무료이고 나머지는 "프리미엄 템플릿" 구매로 열린다.
    var isPremium: Bool { self != .basic }

    /// 투명 스티커 뒤에 깔리는 인스타그램 스토리 배경색. 시트 미리보기도 같은 색을 칠해
    /// 실제 스토리와 똑같이 보이게 한다.
    var storyBackground: DSTemplateColor { spec.storyBackground }

    /// 인스타그램 공유 API에 넘기는 `RRGGBB`
    var storyBackgroundHex: String { storyBackground.hex }

    var storyBackgroundColor: Color { storyBackground.color }

    var photoSlotCount: Int { spec.photoSlotCount }
    var fixedPhotoSlotAspect: CGFloat? { spec.fixedPhotoAspect }
    var defaultPhotoAspectRatio: CGSize? { spec.defaultPhotoAspectRatio }
    var photoIsGrayscale: Bool { spec.photoIsGrayscale }
    var contentBox: CGSize { spec.contentBox }
    var renderScale: CGFloat { spec.renderScale }

    /// 이 템플릿의 레이아웃 단위로 나타낸 스토리 캔버스 — 뷰에 제안하는 크기
    var layoutCanvasSize: CGSize {
        CGSize(width: ShareCanvas.width / renderScale, height: ShareCanvas.height / renderScale)
    }

    /// 템플릿 콘텐츠(배경 없음)를 `ShareCanvas.contentBox`에 맞게 줄이거나 키워 투명한 1080x1920 스토리
    /// 프레임 가운데에 그린다. 프레임 전체 크기의 스티커라 시트 미리보기와 정확히 같은 자리에 놓이고,
    /// 모든 템플릿이 비슷한 크기로 나온다.
    @MainActor
    func renderImage(data: ShareTemplateData) -> UIImage? {
        // 00은 예전과 똑같이 화면 캡처 방식으로 만든다.
        if self == .basic { return Template00BasicView.snapshot(data: data) }

        guard var content = renderContent(data: data, scale: renderScale * ShareCanvas.outputScale) else { return nil }

        // 캔버스 px 단위의 콘텐츠 크기 (00은 pt 단위로 레이아웃된다)
        let contentSize = CGSize(width: content.size.width * renderScale, height: content.size.height * renderScale)
        let fit = ShareCanvas.fitScale(forContentSize: contentSize, in: contentBox)
        // 작은 템플릿은 키워야 하니, 비트맵을 늘리지 않고 큰 배율로 다시 렌더링해 글자를 선명하게 유지한다.
        if fit > 1.01, let sharper = renderContent(data: data, scale: renderScale * ShareCanvas.outputScale * fit) {
            content = sharper
        }

        let drawSize = CGSize(width: contentSize.width * fit, height: contentSize.height * fit)
        let format = UIGraphicsImageRendererFormat()
        format.scale = ShareCanvas.outputScale
        format.opaque = false
        return UIGraphicsImageRenderer(size: ShareCanvas.size, format: format).image { _ in
            content.draw(in: CGRect(
                x: (ShareCanvas.width - drawSize.width) / 2,
                y: (ShareCanvas.height - drawSize.height) / 2,
                width: drawSize.width,
                height: drawSize.height
            ))
        }
    }

    /// 템플릿 콘텐츠만, 콘텐츠 영역에 맞게 잘라 나머지는 투명하게 렌더링한다.
    @MainActor
    private func renderContent(data: ShareTemplateData, scale: CGFloat) -> UIImage? {
        let renderer = ImageRenderer(content: view(data: data))
        renderer.scale = scale
        renderer.proposedSize = ProposedViewSize(layoutCanvasSize)
        renderer.isOpaque = false
        return renderer.uiImage
    }

    @ViewBuilder
    func view(data: ShareTemplateData) -> some View {
        switch self {
        case .basic:
            Template00BasicView(data: data)
        case .monoSpread:
            Template10MonoSpreadView(data: data)
        case .photoBooth:
            Template03PhotoBoothView(data: data)
        case .envelope:
            Template09EnvelopeView(data: data)
        case .polaroid:
            Template01PolaroidView(data: data)
        case .calendar:
            Template05CalendarView(data: data)
        case .heart:
            Template11HeartView(data: data)
        case .receipt:
            Template07ReceiptView(data: data)
        case .nowPlaying:
            Template13NowPlayingView(data: data)
        case .locket:
            Template12LocketView(data: data)
        case .receipt2:
            Template08Receipt2View(data: data)
        case .polaroid2:
            Template02Polaroid2View(data: data)
        case .calendar2:
            Template06Calendar2View(data: data)
        case .photoBooth2:
            Template04PhotoBooth2View(data: data)
        }
    }
}

/// 템플릿 하나의 설정
struct ShareTemplateSpec {
    /// 공유 시트에 보이는 영문 이름
    var name: String
    /// 투명 스티커 뒤에 깔리는 인스타그램 스토리 배경색
    var storyBackground: DSTemplateColor = .white
    /// 스토리에서 콘텐츠를 맞춰 넣는 박스. 큰 템플릿은 공통 박스에서 눈에 띄게 작게 나와 더 큰 박스를 쓴다.
    var contentBox: CGSize = ShareCanvas.contentBox
    /// 사진 수 (여러 장짜리 템플릿은 칸마다 따로 편집한다)
    var photoSlotCount: Int = 1
    /// 사진과 관계없이 고정된 사진 틀의 가로 / 세로 비율. `nil`이면 틀이 (고른) 사진 비율을 따른다.
    var fixedPhotoAspect: CGFloat? = nil
    /// 사용자가 자르기 비율을 고르기 전의 기본 비율 (가로 x 세로)
    var defaultPhotoAspectRatio: CGSize? = nil
    /// 사진 컬러의 디자인 기본값. 사용자가 공유 시트에서 템플릿별로 바꿀 수 있다.
    var photoIsGrayscale: Bool = false
    /// 레이아웃 1pt당 출력 픽셀 수 (00만 pt 단위로 레이아웃해 1보다 크다)
    var renderScale: CGFloat = 1
}

private extension CGSize {
    /// 위아래가 긴 템플릿용 큰 박스 (스토리 UI가 가릴 수 있는 위아래 영역에 조금 걸친다)
    static let large = CGSize(width: 1000, height: 1800)
}

extension CGSize {
    /// 가로 / 세로 비율
    var aspect: CGFloat { width / max(height, 0.0001) }
}
