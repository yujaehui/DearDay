//
//  DSFont.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 앱 전체에서 쓰는 폰트 토큰. 기본 서체는 Pretendard이다. 화면에서는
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

    // MARK: - 고정 크기

    /// Pretendard 고정 크기
    case pretendard(_ size: CGFloat, _ weight: Font.Weight = .regular)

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
}

/// 번들한 폰트의 PostScript 이름
enum FontName {
    static let pretendardRegular = "Pretendard-Regular"
    static let pretendardMedium = "Pretendard-Medium"
    static let pretendardSemiBold = "Pretendard-SemiBold"
    static let pretendardBold = "Pretendard-Bold"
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
