//
//  DDay.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/31/24.
//

import Foundation
import RealmSwift

enum DDayType: String, CaseIterable, PersistableEnum, Codable {
    case dDay = "D-DAY"
    case numberOfDays = "날짜 수"
}

enum RepeatType: String, CaseIterable, PersistableEnum, Codable {
    case none
    case month = "매월"
    case year = "매년"
}

final class DDay: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var pk: ObjectId
    @Persisted var type: DDayType
    @Persisted var title: String
    @Persisted var date: Date
    @Persisted var isLunarDate: Bool
    @Persisted var convertedSolarDateFromLunar: Date?
    @Persisted var startFromDayOne: Bool
    @Persisted var isRepeatOn: Bool
    @Persisted var repeatType: RepeatType = .none
    /// 디데이가 들어 있는 폴더. `nil`이면 폴더 없이 메인 디데이 목록에 보인다.
    @Persisted var folderID: ObjectId?
        
    convenience init(type: DDayType, 
                     title: String,
                     date: Date,
                     isLunarDate: Bool,
                     convertedSolarDateFromLunar: Date?,
                     startFromDayOne: Bool,
                     isRepeatOn: Bool,
                     repeatType: RepeatType,
                     folderID: ObjectId? = nil) {
        self.init()
        self.folderID = folderID
        self.type = type
        self.title = title
        self.date = date
        self.isLunarDate = isLunarDate
        self.convertedSolarDateFromLunar = convertedSolarDateFromLunar
        self.startFromDayOne = type == .dDay ? false : true
        self.isRepeatOn = repeatType == .none ? false : true
        self.repeatType = repeatType
    }
}

struct DDayItem: Codable {
    let pk: String
    let type: DDayType
    let title: String
    let date: Date
    let isLunarDate: Bool
    let convertedSolarDateFromLunar: Date?
    let startFromDayOne: Bool
    let isRepeatOn: Bool
    let repeatType: RepeatType
    /// 폴더 pk 문자열 (`nil`이면 폴더 없음). 예전 앱 그룹 JSON에는 없는 값이라 옵셔널로 둔다.
    let folderID: String?
    
    init(from dDay: DDay) {
        self.pk = dDay.pk.stringValue
        self.type = dDay.type
        self.title = dDay.title
        self.date = dDay.date
        self.isLunarDate = dDay.isLunarDate
        self.convertedSolarDateFromLunar = dDay.convertedSolarDateFromLunar
        self.startFromDayOne = dDay.startFromDayOne
        self.isRepeatOn = dDay.isRepeatOn
        self.repeatType = dDay.repeatType
        self.folderID = dDay.folderID?.stringValue
    }
}

/// 디데이를 묶어 두는 폴더
final class DDayFolder: Object, ObjectKeyIdentifiable {
    @Persisted(primaryKey: true) var pk: ObjectId
    @Persisted var name: String
    @Persisted var createdAt: Date = Date()

    convenience init(name: String) {
        self.init()
        self.name = name
    }
}

/// 화면에서 쓰는 폴더 값
struct DDayFolderItem: Identifiable, Hashable {
    let id: String
    let name: String
    let createdAt: Date

    init(from folder: DDayFolder) {
        self.id = folder.pk.stringValue
        self.name = folder.name
        self.createdAt = folder.createdAt
    }
}

