//
//  Template05CalendarView.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 05 — 캘린더. 사진이 있으면 표시 날짜(시작일 또는 디데이) 주변 2주를, 없으면 한 달 전체를 보여준다. 두 버전 모두 마지막 줄을
/// 합친 칸에 캡션이 들어간다. 제목과 캡션은 디필레이아 서체를 쓴다.
struct Template05CalendarView: View {
    let data: ShareTemplateData

    private let accent = Color.ds(.template(.calendarAccent))
    private let gridLine = Color.ds(.template(.calendarGridLine))
    /// 달력 선 굵기 — 1px은 너무 얇아 살짝 굵게
    private let gridLineWidth: CGFloat = 1.5
    /// 캡션과 제목이 함께 쓰는 글자 크기 (사진 있음 52 / 없음 80)
    private var captionFontSize: CGFloat { data.hasPhoto ? 52 : 80 }
    private let numberColor = Color.ds(.template(.calendarNumber))
    private let labelColor = Color.ds(.template(.calendarLabel))
    private let weekdaySymbols = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    private var contentWidth: CGFloat { ShareCanvas.width - 60 * 2 }
    private var columnWidth: CGFloat { contentWidth / 7 }

    /// 스펙의 "Mon...Sun" 순서에 맞춘 월요일 시작 양력 달력
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        return cal
    }

    var body: some View {
        VStack(spacing: 0) {
            // 제목은 아래 캡션(D+116 since … / D-30 on …)과 같은 서체·크기. 길면 두 줄까지 보여준다.
            // 디필레이아는 Regular 하나뿐이라 겹쳐 그려 조금 굵어 보이게 한다.
            titleText
                .dsFauxBold()

            if let image = data.photo {
                AspectFillingPhoto(image: image, specWidth: contentWidth, specHeight: 620, anchor: .width, grayscale: data.isPhotoGrayscale(for: .calendar), adjustment: data.photoAdjustment(forSlot: 0))
                    .padding(.top, 40)
                calendarGrid(weeks: twoWeeks, rowHeight: 118, numberFontSize: 22, heartSize: 52, captionFontSize: captionFontSize, captionText: "\(data.dDayTextWithPrefix) \(data.dateWord) \(data.dateText)")
                    .padding(.top, 40)
            } else {
                calendarGrid(weeks: fullMonth, rowHeight: 186, numberFontSize: 24, heartSize: 78, captionFontSize: captionFontSize, captionText: data.dDayTextWithPrefix)
                    .padding(.top, 40)
            }

            Text("Dear Day")
                .dsFont(.pretendard(20))
                .tracking(20 * 0.26)
                .foregroundStyle(labelColor)
                .padding(.top, 40)
        }
        .frame(width: contentWidth)
    }

    private var titleText: some View {
        Text(data.title)
            .dsFont(.diphylleia(captionFontSize))
            .foregroundStyle(accent)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - 그리드

    private func calendarGrid(weeks: [[Date]], rowHeight: CGFloat, numberFontSize: CGFloat, heartSize: CGFloat, captionFontSize: CGFloat, captionText: String) -> some View {
        VStack(spacing: 0) {
            monthHeader
            weekdayHeader
            ForEach(weeks.indices, id: \.self) { rowIndex in
                let isLastRow = rowIndex == weeks.count - 1
                HStack(spacing: 0) {
                    dayCell(date: weeks[rowIndex][0], rowHeight: rowHeight, numberFontSize: numberFontSize, heartSize: heartSize)
                    if isLastRow {
                        captionCell(text: captionText, fontSize: captionFontSize, rowHeight: rowHeight)
                    } else {
                        ForEach(1..<7, id: \.self) { col in
                            dayCell(date: weeks[rowIndex][col], rowHeight: rowHeight, numberFontSize: numberFontSize, heartSize: heartSize)
                        }
                    }
                }
            }
        }
        .overlay(Rectangle().stroke(gridLine, lineWidth: gridLineWidth))
    }

    /// 달력 위의 월·연도 (예: "May" ··· "2023"). 사진 있는 버전은 2주만 보여줘서 어느 달인지 알 수 있게 한다.
    private var monthHeader: some View {
        let fontSize: CGFloat = data.hasPhoto ? 44 : 60
        return HStack(alignment: .firstTextBaseline) {
            Text(ShareTemplateData.englishDate(data.displayDate, format: "MMMM"))
                .dsFont(.diphylleia(fontSize))
                .foregroundStyle(accent)
                .dsFauxBold()
            Spacer()
            Text(ShareTemplateData.englishDate(data.displayDate, format: "yyyy"))
                .dsFont(.courierPrime(fontSize * 0.5))
                .foregroundStyle(labelColor)
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .frame(width: contentWidth)
        .overlay(alignment: .bottom) {
            Rectangle().fill(gridLine).frame(height: gridLineWidth)
        }
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(weekdaySymbols.indices, id: \.self) { index in
                Text(weekdaySymbols[index])
                    .dsFont(.pretendard(19))
                    .tracking(19 * 0.26)
                    .foregroundStyle(index == 6 ? accent : labelColor)
                    .frame(width: columnWidth)
                    .padding(.vertical, 12)
            }
        }
    }

    private func dayCell(date: Date, rowHeight: CGFloat, numberFontSize: CGFloat, heartSize: CGFloat) -> some View {
        let isReferenceDay = calendar.isDate(date, inSameDayAs: data.displayDate)
        return ZStack(alignment: .topLeading) {
            Text(String(calendar.component(.day, from: date)))
                .dsFont(.courierPrime(numberFontSize))
                .foregroundStyle(isReferenceDay ? accent : numberColor)
                .padding(.top, 9)
                .padding(.leading, 12)

            if isReferenceDay {
                Image(systemName: "heart.fill")
                    .dsFont(.pretendard(heartSize))
                    .foregroundStyle(accent)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(width: columnWidth, height: rowHeight, alignment: .topLeading)
        .overlay(Rectangle().stroke(gridLine, lineWidth: gridLineWidth))
    }

    private func captionCell(text: String, fontSize: CGFloat, rowHeight: CGFloat) -> some View {
        Text(text)
            .dsFont(.diphylleia(fontSize))
            .foregroundStyle(accent)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            // 칸 테두리에 글자가 닿지 않게 좌우 여백을 둔다.
            .padding(.horizontal, 24)
            .frame(width: columnWidth * 6, height: rowHeight)
            .overlay(Rectangle().stroke(gridLine, lineWidth: gridLineWidth))
    }

    // MARK: - 날짜 계산

    /// 표시 날짜가 속한 주와 그다음 주 — "기준일 주변 2주". 기준 주를 먼저 둬서 하트 표시가 어느 칸에든 올 수
    /// 있게 한다. 마지막 줄은 스펙에서 2~7번째 칸을 캡션으로 합치므로 기준일이 그 줄에 오면 안 된다.
    private var twoWeeks: [[Date]] {
        guard let refWeekStart = calendar.dateInterval(of: .weekOfYear, for: data.displayDate)?.start else { return [] }
        let nextWeekStart = calendar.date(byAdding: .day, value: 7, to: refWeekStart) ?? refWeekStart
        return [week(startingAt: refWeekStart), week(startingAt: nextWeekStart)]
    }

    /// 표시 날짜가 속한 달을 덮는 월요일 시작 6주(42일) 그리드
    private var fullMonth: [[Date]] {
        guard let monthStart = calendar.dateInterval(of: .month, for: data.displayDate)?.start,
              let gridStart = calendar.dateInterval(of: .weekOfYear, for: monthStart)?.start else { return [] }
        return (0..<6).map { week(startingAt: calendar.date(byAdding: .day, value: $0 * 7, to: gridStart) ?? gridStart) }
    }

    private func week(startingAt start: Date) -> [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }
}

#Preview {
    Template05CalendarView(
        data: ShareTemplateData(dDayItem: .preview, dDayText: "+116", dDayImage: ShareTemplatePreviewFixture.samplePhoto())
    )
    .scaleEffect(0.28)
}
