//
//  DearDayWidget.swift
//  DearDayWidget
//
//  Created by Jaehui Yu on 11/15/24.
//

import WidgetKit
import SwiftUI

// MARK: - 프로바이더
struct Provider: AppIntentTimelineProvider {
    private var apiService = APIService()

    func placeholder(in context: Context) -> SelectedDDayEntry {
        let configuration = ConfigurationDearDayIntent()
        let currentDate = Date()
        let dDay = configuration.selectedDDay ?? configuration.defaultSelectedDDay()
        let dDayText = calculateDDaySync(from: dDay.date, type: dDay.type, isLunar: dDay.isLunarDate, startFromDayOne: dDay.startFromDayOne, repeatType: dDay.repeatType)
        let image = ImageDocumentManager.shared.loadImageFromDocument(fileName: "\(dDay.id)", maxPixelSize: 800)
        return SelectedDDayEntry(date: currentDate, configuration: configuration, dDay: dDay, dDayText: dDayText, backgroundImage: image)
    }

    func snapshot(for configuration: ConfigurationDearDayIntent, in context: Context) async -> SelectedDDayEntry {
        let currentDate = Date()
        let dDay = configuration.selectedDDay ?? configuration.defaultSelectedDDay()
        let dDayText = calculateDDaySync(from: dDay.date, type: dDay.type, isLunar: dDay.isLunarDate, startFromDayOne: dDay.startFromDayOne, repeatType: dDay.repeatType)
        let image = ImageDocumentManager.shared.loadImageFromDocument(fileName: "\(dDay.id)", maxPixelSize: 800)
        return SelectedDDayEntry(date: currentDate, configuration: configuration, dDay: dDay, dDayText: dDayText, backgroundImage: image)
    }

    func timeline(for configuration: ConfigurationDearDayIntent, in context: Context) async -> Timeline<SelectedDDayEntry> {
        let currentDate = Date()
        let dDay = configuration.selectedDDay ?? configuration.defaultSelectedDDay()
        let dDayText = calculateDDaySync(from: dDay.date, type: dDay.type, isLunar: dDay.isLunarDate, startFromDayOne: dDay.startFromDayOne, repeatType: dDay.repeatType)
        let image = ImageDocumentManager.shared.loadImageFromDocument(fileName: "\(dDay.id)", maxPixelSize: 800)
        let entry = SelectedDDayEntry(date: currentDate, configuration: configuration, dDay: dDay, dDayText: dDayText, backgroundImage: image)
        
        // 자정 시간 계산
        let calendar = Calendar.current
        let nextUpdate = calendar.nextDate(after: currentDate, matching: DateComponents(hour: 0, minute: 0), matchingPolicy: .strict)!
        
        // 타임라인 생성
        return Timeline(entries: [entry], policy: .after(nextUpdate))
    }
}

extension Provider {
    private func calculateDDaySync(from date: Date, type: DDayType, isLunar: Bool, startFromDayOne: Bool, repeatType: RepeatType) -> String {
        let calendar = Calendar.current
        var adjustedDate = date
        
        if isLunar {
            let result = fetchClosestSolarDateSync(from: date, repeatType: repeatType)
            if let closestLunarDate = result.0 {
                adjustedDate = closestLunarDate
            } else if let errorMessage = result.1 {
                return errorMessage
            }
        }
        
        if !isLunar && adjustedDate < Date() {
            adjustedDate = adjustDateForRepeatType(date: adjustedDate, repeatType: repeatType, calendar: calendar)
        }
        
        return DateFormatterManager.shared.calculateDDayString(from: adjustedDate, type: type, startFromDayOne: startFromDayOne, calendar: calendar)
    }
    
    private func fetchClosestSolarDateSync(from date: Date, repeatType: RepeatType) -> (Date?, String?) {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: Date())
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        
        switch repeatType {
        case .none:
            let response = apiService.fetchSolarDateSync(year: year, month: month, day: day)
            return (response.data, response.error?.shortErrorMessage)
        case .year:
            let currentYearResponse = apiService.fetchSolarDateSync(year: currentYear, month: month, day: day)
            if let thisYearDate = currentYearResponse.data,
               calendar.startOfDay(for: thisYearDate) >= calendar.startOfDay(for: Date()) {
                return (thisYearDate, nil)
            }
            
            let nextYearResponse = apiService.fetchSolarDateSync(year: currentYear + 1, month: month, day: day)
            return (nextYearResponse.data, nextYearResponse.error?.shortErrorMessage)
        case .month:
            return (nil, nil)
        }
    }
    
    private func adjustDateForRepeatType(date: Date, repeatType: RepeatType, calendar: Calendar) -> Date {
        var adjustedDate = date
        
        switch repeatType {
        case .none: break
        case .year:
            while adjustedDate < Date() {
                if let newDate = calendar.date(byAdding: .year, value: 1, to: adjustedDate) {
                    adjustedDate = newDate
                }
            }
        case .month:
            while adjustedDate < Date() {
                if let newDate = calendar.date(byAdding: .month, value: 1, to: adjustedDate) {
                    adjustedDate = newDate
                }
            }
        }
        return adjustedDate
    }
}

// MARK: - 엔트리
struct SelectedDDayEntry: TimelineEntry {
    let date: Date
    let configuration: ConfigurationDearDayIntent
    let dDay: DDayEntity
    let dDayText: String
    let backgroundImage: UIImage?
}

// MARK: - 엔트리 뷰
struct DearDayWidgetEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily
    var entry: Provider.Entry
    
    var body: some View {
        switch widgetFamily {
        case .systemSmall:
            SmallWidgetView(entry: entry)
                .containerBackground(Color.ds(.background), for: .widget)
        default:
            MediumAndLargeWidgetView(entry: entry)
                .containerBackground(Color.ds(.background), for: .widget)
        }
    }
}

struct SmallWidgetView: View {
    var entry: Provider.Entry
    
    var body: some View {
        if let image = entry.backgroundImage {
            VStack {
                VStack(alignment: .leading) {
                    Text(entry.dDay.title)
                        .dsForeground(.onPhoto)
                        .dsFont(.pretendard(14))
                        .lineLimit(1)
                    Spacer()
                    HStack {
                        Spacer()
                        Text(entry.dDayText)
                            .dsForeground(.onPhoto)
                            .dsFont(.pretendard(23.8))
                    }
                }
                .padding()
            }
            .background {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .edgesIgnoringSafeArea(.all)
            }
        } else {
            VStack(spacing: 10) {
                Text(entry.dDayText)
                    .dsForeground(.textSecondary)
                    .dsFont(.title)
                Text(entry.dDay.title)
                    .dsForeground(.textSecondary)
                    .dsFont(.caption)
                    .lineLimit(1)
                Text(DateFormatterManager.shared.formatDate(entry.dDay.date))
                    .dsForeground(.textTertiary)
                    .dsFont(.caption)
            }
            .padding()
        }
    }
}

struct MediumAndLargeWidgetView: View {
    var entry: Provider.Entry
    
    var body: some View {
        if let image = entry.backgroundImage {
            VStack {
                VStack(alignment: .leading) {
                    Text(entry.dDay.title)
                        .dsForeground(.onPhoto)
                        .dsFont(.title3)
                        .lineLimit(1)
                    Spacer()
                    HStack {
                        VStack(alignment: .leading) {
                            Text("\(DateFormatterManager.shared.formatDate(entry.dDay.date))\(entry.dDay.isLunarDate ? " (음력)" : "")")
                                .dsForeground(.onPhotoSecondary)
                                .dsFont(.callout)
                            if entry.dDay.repeatType != .none {
                                Text("[\(entry.dDay.repeatType.rawValue) 반복]")
                                    .dsForeground(.onPhotoSecondary)
                                    .dsFont(.caption)
                            }
                        }
                        Spacer()
                        Text(entry.dDayText)
                            .dsForeground(.onPhoto)
                            .dsFont(.largeTitle)
                    }
                }
                .padding()
            }
            .background {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .edgesIgnoringSafeArea(.all)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(entry.dDay.title)
                    .asMainTitle()
                HStack {
                    VStack(alignment: .leading) {
                        Text("\(DateFormatterManager.shared.formatDate(entry.dDay.date))\(entry.dDay.isLunarDate ? " (음력)" : "")")
                            .asMainDate()
                        if entry.dDay.repeatType != .none {
                            Text("[\(entry.dDay.repeatType.rawValue) 반복]")
                                .asMainRepeatType()
                        }
                    }
                    Spacer()
                    Text(entry.dDayText)
                        .asMainDDayText()
                }
            }
            .padding()
        }
    }
}

// MARK: - 위젯
struct DearDayWidget: Widget {
    let kind: String = "DearDayIntentWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: ConfigurationDearDayIntent.self,
            provider: Provider()
        ) { entry in
            DearDayWidgetEntryView(entry: entry)
                // 따로 지정하지 않은 텍스트도 디자인 시스템 폰트를 쓰도록 기본값 설정
                .dsFont(.body)
        }
        .configurationDisplayName("D-Day Single Widget")
        .description("Displays a single D-Day.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
        .contentMarginsDisabled()
    }
}
