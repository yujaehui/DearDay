//
//  DSFont.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 앱 전체에서 쓰는 폰트 토큰. 시스템 폰트(SF, Helvetica Neue, Apple SD Gothic Neo)는 쓰지 않고
/// 기본 서체는 Pretendard, 공유 템플릿의 일부 디자인 요소만 전용 서체를 쓴다. 화면에서는
/// `.dsFont(_:)` 모디파이어나 `Font.ds(_:)`로 접근한다.
///
/// 폰트 파일은 `DesignSystem/Fonts`에 있고 Info.plist의 `UIAppFonts`로 등록된다.
/// 위젯은 Pretendard Regular만 번들한다.
///
/// Pretendard는 Regular·Medium·SemiBold·Bold 네 굵기만 번들한다 (파일 하나가 약 1.6MB).
/// 그보다 가는 굵기는 Regular로, 더 두꺼운 굵기는 Bold로 그려진다.
enum DSFont {
    // MARK: - 앱 UI 타이포그래피 (Dynamic Type에 맞춰 크기가 함께 바뀜)

    case largeTitle
    case title
    case title2
    case title3
    case title3Bold
    case headline
    case body
    case callout
    case calloutBold
    case subheadline
    case footnote
    case caption
    case caption2

    // MARK: - 고정 크기 (공유 템플릿처럼 이미지로 렌더링되는 곳)

    /// Pretendard 고정 크기
    case pretendard(_ size: CGFloat, _ weight: Font.Weight = .regular)
    /// 타자기 서체 (07 리시트) — 한글은 나눔고딕코딩
    case courierPrime(_ size: CGFloat, bold: Bool = false)
    /// 두꺼운 그로테스크 (07 리시트 타이틀) — 한글은 Pretendard Bold
    case archivoExtraBold(_ size: CGFloat)
    /// 디필레이아 (05 캘린더의 제목과 캡션) — 한글도 지원
    case diphylleia(_ size: CGFloat)
    /// 그리운 오미리 손글씨 (01 폴라로이드의 제목과 디데이) — 상업적 이용·앱 임베딩 허용, 파일 수정·판매 금지
    case omiri(_ size: CGFloat)
    /// 가는 필기체 (12 로켓) — 한글은 그리운 오미리
    case greatVibes(_ size: CGFloat)
    /// 붓글씨 (12 로켓의 "Dear"와 디데이)
    case mrDafoe(_ size: CGFloat)
    /// 국민대학교 성곡 세리프 (12 로켓의 제목·날짜·Dear Day) — 한글 지원.
    /// 라이선스 CC BY-ND: 상업적 이용 가능, 저작권 표시 필요, 폰트 파일 수정·판매 금지
    case sungkokSerif(_ size: CGFloat)

    var font: Font {
        switch self {
        case .largeTitle: return Self.textStyle(34, .regular, relativeTo: .largeTitle)
        case .title: return Self.textStyle(28, .regular, relativeTo: .title)
        case .title2: return Self.textStyle(22, .regular, relativeTo: .title2)
        case .title3: return Self.textStyle(20, .regular, relativeTo: .title3)
        case .title3Bold: return Self.textStyle(20, .bold, relativeTo: .title3)
        case .headline: return Self.textStyle(17, .semibold, relativeTo: .headline)
        case .body: return Self.textStyle(17, .regular, relativeTo: .body)
        case .callout: return Self.textStyle(16, .regular, relativeTo: .callout)
        case .calloutBold: return Self.textStyle(16, .bold, relativeTo: .callout)
        case .subheadline: return Self.textStyle(15, .regular, relativeTo: .subheadline)
        case .footnote: return Self.textStyle(13, .regular, relativeTo: .footnote)
        case .caption: return Self.textStyle(12, .regular, relativeTo: .caption)
        case .caption2: return Self.textStyle(11, .regular, relativeTo: .caption2)
        case .pretendard(let size, let weight):
            return .custom(Self.pretendardName(weight), fixedSize: size)
        case .courierPrime(let size, let bold):
            return Self.withHangul(
                bold ? FontName.courierPrimeBold : FontName.courierPrime,
                bold ? FontName.nanumGothicCodingBold : FontName.nanumGothicCoding,
                size
            )
        case .archivoExtraBold(let size):
            return Self.withHangul(FontName.archivoExtraBold, FontName.pretendardBold, size)
        case .diphylleia(let size):
            return .custom(FontName.diphylleia, fixedSize: size)
        case .omiri(let size):
            return .custom(FontName.omiri, fixedSize: size)
        case .greatVibes(let size):
            // 한글 제목은 같은 손글씨 느낌의 그리운 오미리로
            return Self.withHangul(FontName.greatVibes, FontName.omiri, size)
        case .mrDafoe(let size):
            return Self.withHangul(FontName.mrDafoe, FontName.omiri, size)
        case .sungkokSerif(let size):
            return .custom(FontName.sungkokSerif, fixedSize: size)
        }
    }

    /// 굵기에 맞는 Pretendard 폰트 이름. 번들한 굵기(Regular~Bold) 중 가장 가까운 것을 쓴다.
    static func pretendardName(_ weight: Font.Weight) -> String {
        switch weight {
        case .medium: return FontName.pretendardMedium
        case .semibold: return FontName.pretendardSemiBold
        case .bold, .heavy, .black: return FontName.pretendardBold
        default: return FontName.pretendardRegular
        }
    }

    private static func textStyle(_ size: CGFloat, _ weight: Font.Weight, relativeTo style: Font.TextStyle) -> Font {
        .custom(pretendardName(weight), size: size, relativeTo: style)
    }

    /// 영문은 `latin`, 한글은 `hangul`로 그린다 (CoreText cascade list). 영문 전용 서체에 한글
    /// 제목이 들어와도 시스템 폰트로 떨어지지 않게 한다.
    private static func withHangul(_ latin: String, _ hangul: String, _ size: CGFloat) -> Font {
        guard let base = UIFont(name: latin, size: size) else { return .custom(latin, fixedSize: size) }
        let descriptor = base.fontDescriptor.addingAttributes([
            .cascadeList: [UIFontDescriptor(name: hangul, size: size)]
        ])
        return Font(UIFont(descriptor: descriptor, size: size) as CTFont)
    }
}

/// 번들한 폰트의 PostScript 이름
enum FontName {
    static let pretendardRegular = "Pretendard-Regular"
    static let pretendardMedium = "Pretendard-Medium"
    static let pretendardSemiBold = "Pretendard-SemiBold"
    static let pretendardBold = "Pretendard-Bold"
    static let courierPrime = "CourierPrime-Regular"
    static let courierPrimeBold = "CourierPrime-Bold"
    static let archivoExtraBold = "Archivo-ExtraBold"
    static let diphylleia = "Diphylleia-Regular"
    static let omiri = "GriunOMIRI-Regular"
    static let greatVibes = "GreatVibes-Regular"
    static let mrDafoe = "MrDafoe-Regular"
    static let sungkokSerif = "KMU-SungkokSerif"
    static let nanumGothicCoding = "NanumGothicCoding"
    static let nanumGothicCodingBold = "NanumGothicCoding-Bold"
}

extension Font {
    /// 디자인 시스템 폰트 토큰
    static func ds(_ token: DSFont) -> Font { token.font }
}

extension UIFont {
    /// UIKit 영역(내비게이션 바 등)에서 쓰는 Pretendard
    static func pretendard(_ size: CGFloat, _ weight: Font.Weight = .regular) -> UIFont {
        UIFont(name: DSFont.pretendardName(weight), size: size) ?? .systemFont(ofSize: size)
    }
}
