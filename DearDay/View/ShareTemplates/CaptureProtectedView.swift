//
//  CaptureProtectedView.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/1/26.
//

import SwiftUI

/// 화면에는 보이지만 스크린샷·화면 녹화·미러링에서는 빠지는 뷰. 잠긴(유료) 템플릿 미리보기에 쓴다.
///
/// 비밀번호 입력칸(`isSecureTextEntry`)의 내용이 캡처에서 빠지는 성질을 이용해, 그 내부 레이어 안에
/// 콘텐츠를 넣는다. 애플이 공식 지원하는 API가 아니므로, 내부 구조가 바뀌어 레이어를 못 찾으면 보호 없이
/// 그대로 보여준다 (공유 버튼은 결제 전까지 막혀 있으므로 고화질 이미지는 여전히 나가지 않는다).
///
/// 콘텐츠는 별도 `UIHostingController`에서 그려지므로 바깥의 environment 값이 전달되지 않는다.
/// 필요한 값(탭 동작 등)은 `content` 안에서 직접 지정해야 한다.
struct CaptureProtectedView<Content: View>: UIViewRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    final class Coordinator {
        let host: UIHostingController<Content>
        init(content: Content) {
            host = UIHostingController(rootView: content)
            host.view.backgroundColor = .clear
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(content: content)
    }

    func makeUIView(context: Context) -> UIView {
        let container = Self.secureContainer() ?? UIView()
        container.isUserInteractionEnabled = true
        container.backgroundColor = .clear

        let hostView = context.coordinator.host.view!
        hostView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(hostView)
        NSLayoutConstraint.activate([
            hostView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            hostView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            hostView.topAnchor.constraint(equalTo: container.topAnchor),
            hostView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])
        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.host.rootView = content
    }

    /// 비밀번호 입력칸 안에서 실제로 글자를 그리는 캔버스 뷰를 꺼낸다.
    /// (iOS 버전에 따라 `_UITextLayoutCanvasView` / `_UITextFieldCanvasView`)
    private static func secureContainer() -> UIView? {
        let field = UITextField()
        field.isSecureTextEntry = true
        guard let canvas = field.subviews.first(where: {
            NSStringFromClass(type(of: $0)).contains("CanvasView")
        }) else { return nil }
        canvas.subviews.forEach { $0.removeFromSuperview() }
        canvas.removeFromSuperview()
        return canvas
    }
}
