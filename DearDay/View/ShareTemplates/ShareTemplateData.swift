//
//  ShareTemplateData.swift
//  DearDay
//
//  Created by Jaehui Yu on 8/29/26.
//

import SwiftUI

/// 공유 템플릿 뷰에 필요한 모든 값. 기존 `DDay`에서만 계산하며 새로 저장하는 필드는 없다.
/// `DDayImageCardView`가 쓰던 (dDayItem, dDayText, dDayImage) 조합을 그대로 따른다.
struct ShareTemplateData {
    var dDayItem: DDayItem
    var dDayText: String
    var dDayImage: UIImage?
    /// 공유 시트에서 사용자가 칸별로 고른 사진 (사진 한 장짜리 템플릿은 0번 칸, 여러 장짜리는 0번부터).
    /// 시트가 열려 있는 동안만 유지되고 저장하지 않는다. 고른 사진이 없는 칸은 `dDayImage`를 쓴다.
    var photoOverrides: [Int: UIImage] = [:]
    /// 공유 시트에서 사용자가 비운 칸 — 디데이에 사진이 있어도 사진 없이 보여준다.
    var removedPhotoSlots: Set<Int> = []
    /// 사진 편집기에서 설정한 칸별 확대/위치. `photoOverrides`처럼 시트가 열려 있는 동안만 유지된다.
    var photoAdjustments: [Int: PhotoAdjustment] = [:]
    /// 이 템플릿 사진의 컬러/흑백 선택. `nil`이면 템플릿 디자인 기본값(`ShareTemplateKind.photoIsGrayscale`)을
    /// 쓴다. 시트가 열려 있는 동안만 유지된다.
    var photoGrayscale: Bool? = nil

    var title: String { dDayItem.title }
    /// 사진 한 장짜리 템플릿이 보여주는 사진: 0번 칸에 고른 사진, 없으면 디데이 사진
    var photo: UIImage? { photo(forSlot: 0) }
    var hasPhoto: Bool { photo != nil }

    /// 여러 장짜리 템플릿의 `index`번 칸 사진: 사용자가 고른 사진, 없으면 디데이 사진
    func photo(forSlot index: Int) -> UIImage? {
        if removedPhotoSlots.contains(index) { return nil }
        return photoOverrides[index] ?? dDayImage
    }

    /// `kind`의 사진을 흑백으로 그릴지 — 사용자 선택, 없으면 디자인 기본값
    func isPhotoGrayscale(for kind: ShareTemplateKind) -> Bool {
        photoGrayscale ?? kind.photoIsGrayscale
    }

    func photoAdjustment(forSlot index: Int) -> PhotoAdjustment {
        photoAdjustments[index] ?? PhotoAdjustment()
    }

    // MARK: - 날짜

    /// 날짜 수 타입(시작일부터 세는 기념일)인지. 아니면 D-Day 타입(목표일까지 세는 디데이)이다.
    var isCountingUp: Bool { dDayItem.type == .numberOfDays }

    /// 템플릿에 표시하는 날짜 — 날짜 수 타입은 시작일, D-Day 타입은 디데이 당일.
    ///
    /// D-Day 타입은 반복(매월/매년)이나 음력이면 실제 디데이가 저장된 날짜와 다르므로, 화면에 보이는 디데이
    /// 텍스트("-30", "+5", "D-DAY")에서 거꾸로 계산한다 — 그래야 디데이 숫자와 날짜가 항상 맞는다.
    var displayDate: Date {
        guard !isCountingUp else { return anniversaryBaseDate }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        if dDayText == "D-DAY" { return today }
        guard let signed = Int(dDayText.filter { $0.isNumber || $0 == "-" || $0 == "+" }) else {
            return anniversaryBaseDate
        }
        // "+5"는 디데이가 5일 지났다는 뜻, "-30"은 30일 남았다는 뜻이다.
        return calendar.date(byAdding: .day, value: -signed, to: today) ?? anniversaryBaseDate
    }

    /// `2024.09.22` — 모든 템플릿에서 같은 형식. 스토리 카드에는 요일, 음력, 반복 정보를 표시하지 않는다.
    var dateText: String { Self.formattedDate(displayDate) }

    /// D-Day 타입에서 디데이가 아직 오지 않았는지 ("-30")
    var isUpcoming: Bool { !isCountingUp && dDayText.hasPrefix("-") }
    /// D-Day 타입에서 오늘이 디데이인지
    var isDDayToday: Bool { !isCountingUp && dDayText == "D-DAY" }

    /// 숫자가 무엇을 세는지 설명하는 영어 문구. 날짜 수 타입은 `countingUp`, D-Day 타입은 디데이 전·당일·이후에
    /// 따라 나머지 셋 중 하나를 쓴다.
    func countLabel(countingUp: String, upcoming: String, today: String, passed: String) -> String {
        if isCountingUp { return countingUp }
        if isDDayToday { return today }
        return isUpcoming ? upcoming : passed
    }

    /// 날짜 앞에 붙이는 말 — 날짜 수 타입은 "since", D-Day 타입은 "on"
    var dateWord: String { isCountingUp ? "since" : "on" }

    /// `dDayText`에 담긴 숫자의 절댓값 ("+116" -> 116, "-30" -> 30, "D-DAY" -> 0, "3 years" -> 3).
    /// 디데이 텍스트 형식은 그대로 두고, 숫자만 따로 필요한 템플릿을 위해 꺼낸다.
    var dayCount: Int {
        if dDayItem.type == .dDay, dDayText == "D-DAY" { return 0 }
        let digits = dDayText.filter(\.isNumber)
        return Int(digits) ?? 0
    }

    /// "D" + dDayText (예: "+116" -> "D+116"). "D-DAY"에 D가 두 번 붙지 않게 막는다.
    var dDayTextWithPrefix: String {
        dDayText.hasPrefix("D") ? dDayText : "D\(dDayText)"
    }

    /// 음력 디데이가 실제로 세기 시작하는 날짜 — `AnniversaryView`의 기준일 선택과 같다.
    private var anniversaryBaseDate: Date {
        (dDayItem.isLunarDate ? dDayItem.convertedSolarDateFromLunar : nil) ?? dDayItem.date
    }

    /// 시작일에서 `days`일이 지난 날짜 — `AnniversaryView`가 기념일 목록에 쓰는 것과 같은 계산
    /// (`startFromDayOne` 반영)을 정해진 간격 대신 임의의 일수에 적용한다.
    func milestoneDate(daysSinceStart days: Int, calendar: Calendar = .current) -> Date {
        let offset = dDayItem.startFromDayOne ? days - 1 : days
        return calendar.date(byAdding: .day, value: offset, to: anniversaryBaseDate) ?? anniversaryBaseDate
    }

    /// 시작일의 첫 1주년
    func oneYearAnniversaryDate(calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .year, value: 1, to: anniversaryBaseDate) ?? anniversaryBaseDate
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter
    }()

    /// `dateText`와 같은 형식으로 날짜를 만든다. 여러 기념일 날짜를 함께 보여주는 목록에서 쓴다.
    static func formattedDate(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }

    private static let englishFormatters = NSCache<NSString, DateFormatter>()

    /// 영어 표기 날짜 조각 (예: "MMMM" -> "June", "EEE" -> "Wed")
    static func englishDate(_ date: Date, format: String) -> String {
        let key = format as NSString
        let formatter = englishFormatters.object(forKey: key) ?? {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = format
            englishFormatters.setObject(formatter, forKey: key)
            return formatter
        }()
        return formatter.string(from: date)
    }
}
