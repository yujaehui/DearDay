//
//  DDayRepository.swift
//  DearDay
//
//  Created by Jaehui Yu on 10/31/24.
//

import Foundation
import RealmSwift

final class DDayRepository: DDayRepositoryProtocol {
    /// 저장소를 열 수 없으면(디스크 공간 부족, 파일 손상 등) `nil` — 앱을 종료시키지 않고 빈 목록으로 동작한다.
    private let realm: Realm?
    
    init() {
        realm = Self.openRealm()
    }
    
    private static func openRealm() -> Realm? {
        do {
            return try Realm()
        } catch {
            print("Realm을 열 수 없습니다: \(error)")
            return nil
        }
    }
    
    func fetchItem() -> [DDay] {
        // 다른 곳(위젯 등)에서 바뀐 내용까지 읽도록 새로 연다.
        guard let realm = Self.openRealm() else { return [] }
        return Array(realm.objects(DDay.self))
    }
    
    func createItem(_ item: DDay) {
        guard let realm else { return }
        do {
            try realm.write {
                realm.add(item)
            }
        } catch {
            print(error)
        }
    }
    
    func updateItem(_ originalItem: DDay, updatedItem: DDay) {
        guard let realm else { return }
        guard let originalItem = realm.object(ofType: DDay.self, forPrimaryKey: originalItem.pk) else {
            print("수정하려는 객체를 찾을 수 없습니다.")
            return
        }
        
        do {
            try realm.write {
                originalItem.title = updatedItem.title
                originalItem.date = updatedItem.date
                originalItem.isLunarDate = updatedItem.isLunarDate
                originalItem.convertedSolarDateFromLunar = updatedItem.convertedSolarDateFromLunar
                originalItem.startFromDayOne = updatedItem.startFromDayOne
                originalItem.isRepeatOn = updatedItem.isRepeatOn
                originalItem.repeatType = updatedItem.repeatType
                originalItem.folderID = updatedItem.folderID

            }
        } catch {
            print(error)
        }
    }
    
    func deleteItem(_ item: DDay) {
        guard let realm else { return }
        guard let item = realm.object(ofType: DDay.self, forPrimaryKey: item.pk) else {
            print("삭제하려는 객체를 찾을 수 없습니다.")
            return
        }
        
        do {
            try realm.write {
                realm.delete(item)
            }
        } catch {
            print("Realm 삭제 중 오류 발생: \(error)")
        }
    }

    func moveItem(pk: ObjectId, toFolder folderID: ObjectId?) {
        guard let realm else { return }
        guard let item = realm.object(ofType: DDay.self, forPrimaryKey: pk) else { return }
        do {
            try realm.write {
                item.folderID = folderID
            }
        } catch {
            print(error)
        }
    }

    // MARK: - 폴더

    func fetchFolders() -> [DDayFolder] {
        guard let realm = Self.openRealm() else { return [] }
        return Array(realm.objects(DDayFolder.self).sorted(byKeyPath: "createdAt"))
    }

    @discardableResult
    func createFolder(name: String) -> DDayFolder {
        guard let realm else { return DDayFolder(name: name) }
        let folder = DDayFolder(name: name)
        do {
            try realm.write {
                realm.add(folder)
            }
        } catch {
            print(error)
        }
        return folder
    }

    func renameFolder(pk: ObjectId, name: String) {
        guard let realm else { return }
        guard let folder = realm.object(ofType: DDayFolder.self, forPrimaryKey: pk) else { return }
        do {
            try realm.write {
                folder.name = name
            }
        } catch {
            print(error)
        }
    }

    /// 폴더를 지운다. 안에 있던 디데이는 지우지 않고 폴더 없음으로 옮긴다.
    func deleteFolder(pk: ObjectId) {
        guard let realm else { return }
        guard let folder = realm.object(ofType: DDayFolder.self, forPrimaryKey: pk) else { return }
        do {
            try realm.write {
                realm.objects(DDay.self).where { $0.folderID == pk }.forEach { $0.folderID = nil }
                realm.delete(folder)
            }
        } catch {
            print("Realm 폴더 삭제 중 오류 발생: \(error)")
        }
    }
}
