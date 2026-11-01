//
//  DDayRepositoryProtocol.swift
//  DearDay
//
//  Created by Jaehui Yu on 11/21/24.
//

import Foundation
import RealmSwift

protocol DDayRepositoryProtocol {
    func fetchItem() -> [DDay]
    func createItem(_ item: DDay)
    func updateItem(_ originalItem: DDay, updatedItem: DDay)
    func deleteItem(_ item: DDay)
    func moveItem(pk: ObjectId, toFolder folderID: ObjectId?)

    // 폴더
    func fetchFolders() -> [DDayFolder]
    @discardableResult func createFolder(name: String) -> DDayFolder
    func renameFolder(pk: ObjectId, name: String)
    func deleteFolder(pk: ObjectId)
}
