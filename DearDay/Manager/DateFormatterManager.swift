//
//  DateFormatterManager.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/15/24.
//

import Foundation

final class DateFormatterManager {
    static let shared = DateFormatterManager()
    private init() {}
    
    /// 목록·상세·입력 화면에서 자주 불리므로 포매터를 한 번만 만든다.
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd.E"
        return formatter
    }()
    
    func formatDate(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }
    
    func calculateDDayString(from date: Date, type: DDayType, startFromDayOne: Bool, calendar: Calendar) -> String {
        let startDate = calendar.startOfDay(for: date)
        let currentDate = calendar.startOfDay(for: Date())
        let components = calendar.dateComponents([.day], from: startDate, to: currentDate)
        
        switch type {
        case .dDay:
            if let dayDifference = components.day {
                if dayDifference == 0 {
                    return "D-DAY"
                } else if dayDifference > 0 {
                    return "+\(dayDifference)"
                } else {
                    return "\(dayDifference)"
                }
            }
        case .numberOfDays:
            let startDateComponents = calendar.dateComponents([.month, .day], from: startDate)
            let currentDateComponents = calendar.dateComponents([.month, .day], from: currentDate)
            
            if startDateComponents.month == currentDateComponents.month &&
               startDateComponents.day == currentDateComponents.day {
                let yearDifference = calendar.dateComponents([.year], from: startDate, to: currentDate).year ?? 0
                if yearDifference > 0 {
                    return "\(yearDifference) years"
                }
            }
            
            if let dayDifference = components.day {
                let dDayValue = dayDifference + 1
                if dDayValue > 0 {
                    return "+\(dDayValue)"
                } else {
                    return "\(dDayValue - 1)"
                }
            }
        }
        
        return "N/A"
    }
}
