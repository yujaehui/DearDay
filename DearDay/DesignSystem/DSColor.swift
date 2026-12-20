//
//  DSColor.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 앱 전체에서 쓰는 컬러 토큰. 시스템 컬러(.primary, .secondary, .red 등)는 쓰지 않고 여기 정의된
/// 커스텀 컬러만 사용한다. 화면에서는 `.dsForeground(_:)`, `.dsBackground(_:)` 같은 모디파이어나
/// `Color.ds(_:)`로 접근한다.
enum DSColor {
    // MARK: - 앱 UI (라이트/다크 대응)

    /// 본문, 제목 등 가장 강한 텍스트
    case textPrimary
    /// 보조 텍스트 (기존 `.secondary` 자리)
    case textSecondary
    /// 한 단계 더 약한 텍스트 (기존 `.secondary.opacity(0.8)` 자리)
    case textTertiary
    /// 삭제, 오류 등 파괴적인 동작과 경고
    case destructive
    /// 화면 기본 배경
    case background
    /// 그룹 리스트, 시트 등 한 톤 깔린 배경
    case groupedBackground
    /// 카드, 팝업 등 배경 위에 올라가는 면
    case surface
    /// 구분선, 테두리
    case line
    /// 카드 그림자
    case shadow
    /// 주요 버튼 배경과 그 위의 텍스트
    case buttonPrimary
    case onButtonPrimary
    /// 사진이 없을 때 보여주는 빈 칸
    case placeholder
    /// 딤 처리된 배경 (팝업 뒤)
    case dim
    /// 사진 편집기에서 선택된 비율·방향 (iOS 시스템 노랑과 같은 값)
    case selection
    /// 사진 위에 올라가는 텍스트 — 배경이 사진이라 모드와 관계없이 흰색
    case onPhoto
    case onPhotoSecondary

    var color: Color {
        switch self {
        case .textPrimary: return Color(light: "201E1D", dark: "F3F2F2")
        case .textSecondary: return Color(light: "858181", dark: "9E9A9A")
        case .textTertiary: return Color(light: "A6A2A2", dark: "7D7979")
        case .destructive: return Color(light: "D64541", dark: "F0605B")
        case .background: return Color(light: "FFFFFF", dark: "000000")
        case .groupedBackground: return Color(light: "F3F2F2", dark: "000000")
        case .surface: return Color(light: "FFFFFF", dark: "1C1B1B")
        case .line: return Color(light: "D3D0CF", dark: "3A3737")
        case .shadow: return Color(hex: "8E8A8A")
        case .buttonPrimary: return Color(light: "201E1D", dark: "F3F2F2")
        case .onButtonPrimary: return Color(light: "FFFFFF", dark: "201E1D")
        case .placeholder: return Color(light: "E8E6E5", dark: "2C2A2A")
        case .dim: return Color(light: "858181", dark: "3A3737")
        case .selection: return Color(light: "FFCC00", dark: "FFD60A")
        case .onPhoto: return Color(hex: "FFFFFF")
        case .onPhotoSecondary: return Color(hex: "FFFFFF").opacity(0.8)
        }
    }
}

extension Color {
    /// 디자인 시스템 컬러 토큰
    static func ds(_ token: DSColor) -> Color { token.color }
}
