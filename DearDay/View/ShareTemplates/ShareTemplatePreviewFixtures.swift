//
//  ShareTemplatePreviewFixtures.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import UIKit

/// Xcode 프리뷰와 디버그용 템플릿 내보내기에 쓰는 샘플 데이터.
/// `#Preview`는 릴리스(아카이브) 빌드에서도 컴파일되므로 `#if DEBUG`로 감싸면 안 된다.
extension DDayItem {
    static var preview: DDayItem {
        let dDay = DDay(
            type: .dDay,
            title: "Comet",
            date: Calendar.current.date(byAdding: .day, value: -116, to: Date()) ?? Date(),
            isLunarDate: false,
            convertedSolarDateFromLunar: nil,
            startFromDayOne: false,
            isRepeatOn: false,
            repeatType: .none
        )
        return DDayItem(from: dDay)
    }
}

enum ShareTemplatePreviewFixture {
    /// 실제 에셋 없이 프리뷰/내보내기를 할 수 있도록 만든 단색 임시 사진
    static func samplePhoto(size: CGSize = CGSize(width: 1200, height: 1600)) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        // 흑백 템플릿이 실제로 색을 잃는지 확인할 수 있게 위아래를 다른 색으로 칠한다.
        return renderer.image { context in
            UIColor(red: 0.85, green: 0.35, blue: 0.30, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.30, green: 0.55, blue: 0.85, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: size.height / 2, width: size.width, height: size.height / 2))
        }
    }
}
