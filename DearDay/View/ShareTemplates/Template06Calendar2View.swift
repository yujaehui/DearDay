//
//  Template06Calendar2View.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/4/26.
//

import SwiftUI

/// 06 — Calendar II.
/// 손글씨 느낌의 달력 카드: 맨 위에 제목과 디데이, 그 아래 사진, 표시 날짜(시작일 또는 디데이)가 속한 달 이름, SUN부터 시작하는 달력. 표시 날짜는 동그라미로, 오늘도 같은 달이면 다른 색 동그라미로 표시한다.
struct Template06Calendar2View: View {
    let data: ShareTemplateData

    private static let cardWidth: CGFloat = 760
    private static let horizontalPadding: CGFloat = 52
    /// 사진 너비 — 아래 달력과 좌우 여백이 같도록 달력 너비에 맞춘다. 높이는 사진(또는 고른 자르기
    /// 비율)의 비율대로 정해진다.
    static let photoWidth: CGFloat = cardWidth - horizontalPadding * 2
    /// 사진이 없을 때 보여주는 빈 칸
    private let placeholderSize = CGSize(width: photoWidth, height: 440)

    private var cardWidth: CGFloat { Self.cardWidth }
    private var horizontalPadding: CGFloat { Self.horizontalPadding }
    private var gridWidth: CGFloat { cardWidth - horizontalPadding * 2 }
    private var columnWidth: CGFloat { gridWidth / 7 }
    private let rowHeight: CGFloat = 78
    private let weekdays = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]

    private let ink = Color.ds(.template(.calendar2Ink))
    private let sub = Color.ds(.template(.calendar2Sub))
    private let accent = Color.ds(.template(.calendar2Accent))
    private let todayColor = Color.ds(.template(.calendar2Today))

    /// 일요일 시작 달력
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        return calendar
    }

    var body: some View {
        VStack(spacing: 0) {
            // 맨 위: 한 줄에 제목(왼쪽)과 디데이(오른쪽)
            HStack(alignment: .lastTextBaseline, spacing: 16) {
                Text(data.title)
                    .dsFont(.omiri(44))
                    .foregroundStyle(ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Spacer(minLength: 0)
                Text(data.dDayTextWithPrefix)
                    .dsFont(.omiri(44))
                    .dsFauxBold(1)
                    .foregroundStyle(accent)
                    .lineLimit(1)
                    .fixedSize()
            }

            photo
                .padding(.top, 26)

            Text(monthName)
                .dsFont(.omiri(44))
                .foregroundStyle(ink)
                .padding(.top, 34)

            weekdayHeader
                .padding(.top, 20)

            dateGrid
                .padding(.top, 8)

            HStack {
                Spacer()
                Text("dear day")
                    .dsFont(.omiri(24))
                    .foregroundStyle(sub)
            }
            .padding(.top, 18)
        }
        .padding(.top, 52)
        .padding(.horizontal, horizontalPadding)
        .padding(.bottom, 40)
        .frame(width: cardWidth)
        .background(
            Rectangle()
                .fill(Color.ds(.template(.white)))
                .shadow(color: Color.ds(.template(.black)).opacity(0.12), radius: 18, x: 0, y: 8)
        )
        // 그림자가 스티커 밖으로 잘리지 않게 여유를 둔다.
        .padding(32)
    }

    // MARK: - 머리

    private var monthName: String {
        ShareTemplateData.englishDate(data.displayDate, format: "MMMM").uppercased()
    }

    private var photo: some View {
        Group {
            if let image = data.photo {
                AspectFillingPhoto(
                    image: image,
                    specWidth: Self.photoWidth,
                    specHeight: Self.photoWidth,
                    anchor: .width,
                    grayscale: data.isPhotoGrayscale(for: .calendar2),
                    adjustment: data.photoAdjustment(forSlot: 0)
                )
            } else {
                Color.ds(.template(.photoPlaceholder))
                    .frame(width: placeholderSize.width, height: placeholderSize.height)
                    .overlay(
                        Text("\(data.dateWord) \(data.dateText)")
                            .dsFont(.omiri(44))
                            .foregroundStyle(sub)
                    )
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shareSlotTappable(0)
    }

    // MARK: - 달력

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(weekdays.indices, id: \.self) { index in
                Text(weekdays[index])
                    .dsFont(.omiri(26))
                    .foregroundStyle(index == 0 ? accent : sub)
                    .frame(width: columnWidth)
            }
        }
    }

    /// 표시 날짜가 속한 달의 날짜들. 첫 주 앞쪽은 빈 칸(`nil`)으로 채운다.
    private var weeks: [[Int?]] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: data.displayDate),
              let dayRange = calendar.range(of: .day, in: .month, for: data.displayDate) else { return [] }
        let leading = calendar.component(.weekday, from: monthInterval.start) - calendar.firstWeekday
        var cells: [Int?] = Array(repeating: nil, count: (leading + 7) % 7)
        cells += dayRange.map { Optional($0) }
        while cells.count % 7 != 0 { cells.append(nil) }
        return stride(from: 0, to: cells.count, by: 7).map { Array(cells[$0..<$0 + 7]) }
    }

    private var dateGrid: some View {
        let startDay = calendar.component(.day, from: data.displayDate)
        let today = Date()
        let todayDay: Int? = calendar.isDate(today, equalTo: data.displayDate, toGranularity: .month)
            ? calendar.component(.day, from: today)
            : nil

        return VStack(spacing: 0) {
            ForEach(weeks.indices, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { column in
                        dayCell(weeks[row][column], startDay: startDay, todayDay: todayDay)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func dayCell(_ day: Int?, startDay: Int, todayDay: Int?) -> some View {
        VStack(spacing: 2) {
            if let day {
                let isStart = day == startDay
                let isToday = day == todayDay && !isStart
                ZStack {
                    if isStart || isToday {
                        Circle()
                            .fill(isStart ? accent : todayColor)
                            .frame(width: 50, height: 50)
                    }
                    Text("\(day)")
                        .dsFont(.omiri(32))
                        .foregroundStyle(isStart || isToday ? Color.ds(.template(.white)) : ink)
                }
                .frame(height: 52)

                if isToday {
                    Text("today")
                        .dsFont(.omiri(15))
                        .foregroundStyle(todayColor)
                }
            }
        }
        .frame(width: columnWidth, height: rowHeight, alignment: .top)
    }
}

#Preview {
    Template06Calendar2View(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.4)
}
