//
//  DSModifier.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 디자인 시스템 토큰을 화면에 적용하는 모디파이어
extension View {
    /// 폰트 토큰 적용
    func dsFont(_ token: DSFont) -> some View {
        font(token.font)
    }

    /// 텍스트·아이콘 컬러 토큰 적용
    func dsForeground(_ token: DSColor) -> some View {
        foregroundStyle(token.color)
    }

    /// 배경 컬러 토큰 적용
    func dsBackground(_ token: DSColor) -> some View {
        background(token.color)
    }

    /// 버튼, 토글 등 컨트롤의 강조 컬러 토큰 적용
    func dsTint(_ token: DSColor) -> some View {
        tint(token.color)
    }

    /// 굵기가 하나뿐인 서체(디필레이아, 그리운 오미리 등)를 조금 굵어 보이게 한다. 같은 글자를
    /// `amount`만큼 비켜 겹쳐 그리는 방식이라, 렌더링된 공유 이미지에도 그대로 나온다.
    func dsFauxBold(_ amount: CGFloat = 1.2) -> some View {
        overlay { offset(x: amount) }
            .overlay { offset(y: amount / 2) }
    }

    /// 폰트와 컬러를 한 번에 적용
    func dsText(_ font: DSFont, _ color: DSColor) -> some View {
        self.font(font.font).foregroundStyle(color.color)
    }
}

/// UIKit 기반 컴포넌트(내비게이션 바, 바 버튼)에 Pretendard와 디자인 시스템 컬러를 입힌다.
/// 앱 시작 시 한 번 호출한다.
enum DSAppearance {
    static func apply() {
        let textColor = UIColor(DSColor.textPrimary.color)

        let navigationBar = UINavigationBarAppearance()
        navigationBar.configureWithDefaultBackground()
        navigationBar.titleTextAttributes = [.font: UIFont.pretendard(17, .semibold), .foregroundColor: textColor]
        navigationBar.largeTitleTextAttributes = [.font: UIFont.pretendard(34, .bold), .foregroundColor: textColor]

        let barButton = UIBarButtonItemAppearance()
        barButton.normal.titleTextAttributes = [.font: UIFont.pretendard(17)]
        navigationBar.buttonAppearance = barButton
        navigationBar.backButtonAppearance = barButton

        UINavigationBar.appearance().standardAppearance = navigationBar
        UINavigationBar.appearance().compactAppearance = navigationBar
        UINavigationBar.appearance().scrollEdgeAppearance = navigationBar

        UISegmentedControl.appearance().setTitleTextAttributes([.font: UIFont.pretendard(13, .medium)], for: .normal)
    }
}
