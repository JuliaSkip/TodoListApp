//
//  TodoSubtaskViewModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//

import RealmSwift
import Foundation

class TodoSubtaskR: Object {
    @Persisted(primaryKey: true) var _id: ObjectId
    @Persisted var name: String = ""
    @Persisted var isDone: Bool = false
    @Persisted var isNotificationEnabled: Bool = false
    
    @Persisted(originProperty: "subtasks") var task: LinkingObjects<TodoTaskR>
    
    convenience init(name: String) {
        self.init()
        self.name = name
        self.isDone = false
    }
}
