//
//  DDayImageCardView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/16/24.
//

import SwiftUI
import RealmSwift

struct DDayImageCardView: View {
    var dDayItem: DDayItem
    var dDayText: String
    var dDayImage: UIImage?
    /// 공유 시트 사진 편집기에서 설정한 확대/위치 (공유 템플릿 00 전용). `nil`이면(상세 화면)
    /// 사진을 원래대로 보여준다.
    var photoAdjustment: PhotoAdjustment? = nil
    var photoGrayscale = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(dDayItem.title)
                .asMainTitle()
            if let image = dDayImage {
                if let photoAdjustment {
                    FlexibleAdjustedPhoto(image: image, adjustment: photoAdjustment, grayscale: photoGrayscale)
                        .shareSlotTappable(0)
                } else {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                }
            }
            HStack {
                VStack(alignment: .leading) {
                    Text("\(DateFormatterManager.shared.formatDate(dDayItem.date))\(dDayItem.isLunarDate ? " (음력)" : "")")
                        .asMainDate()
                    if dDayItem.repeatType != .none {
                        Text("[\(dDayItem.repeatType.rawValue) 반복]")
                        .asMainRepeatType()
                    }
                }
                Spacer()
                if isErrorMessage(dDayText) {
                    Text(dDayText)
                        .asMainErrorText()
                } else {
                    Text(dDayText)
                        .asMainDDayText()
                }
            }
        }
        .padding()
    }
    
    private func isErrorMessage(_ text: String) -> Bool {
        let shortErrorMessages = APIServiceError.allCases.map { $0.shortErrorMessage }
        return shortErrorMessages.contains(text)
    }
}
