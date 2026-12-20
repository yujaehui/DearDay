//
//  DDayImageCardView.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/16/24.
//

import SwiftUI
import RealmSwift

/// 상세 화면 카드. 1.2.x와 똑같이 보이도록 디자인 시스템 대신 그때의 시스템 글꼴·색을 쓴다
/// (공유 템플릿 00도 이 카드를 그대로 캡처한다).
struct DDayImageCardView: View {
    var dDayItem: DDayItem
    var dDayText: String
    var dDayImage: UIImage?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(dDayItem.title)
                .foregroundStyle(.secondary)
                .font(.title3)
                .lineLimit(1)
            if let image = dDayImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            }
            HStack {
                VStack(alignment: .leading) {
                    Text("\(DateFormatterManager.shared.formatDate(dDayItem.date))\(dDayItem.isLunarDate ? " (음력)" : "")")
                        .foregroundStyle(.secondary.opacity(0.8))
                        .font(.callout)
                    if dDayItem.repeatType != .none {
                        Text("[\(dDayItem.repeatType.rawValue) 반복]")
                        .foregroundStyle(.secondary.opacity(0.8))
                        .font(.caption)
                    }
                }
                Spacer()
                if isErrorMessage(dDayText) {
                    Text(dDayText)
                        .foregroundStyle(.red)
                        .font(.callout)
                } else {
                    Text(dDayText)
                        .foregroundStyle(.secondary)
                        .font(.largeTitle)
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
