//
//  TodoSubtask+CoreDataProperties.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 10.10.2025.
//
//

import Foundation
import CoreData


extension TodoSubtask {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TodoSubtask> {
        return NSFetchRequest<TodoSubtask>(entityName: "TodoSubtask")
    }

    @NSManaged public var isDone: Bool
    @NSManaged public var name: String?
    @NSManaged public var isNotificationEnabled: Bool
    @NSManaged public var task: TodoTask?

}

extension TodoSubtask : Identifiable {

}
