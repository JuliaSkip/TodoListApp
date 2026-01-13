//
//  DatabaseManager.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import Foundation
import CoreData
import RealmSwift
import SwiftData

enum DatabaseType {
    case coreData, realm, swiftData
}

@MainActor
class DatabaseManager {
    static var sharedType: DatabaseType = .swiftData
    
    private static var swiftDataContainer: ModelContainer = {
        do {
            return try ModelContainer(for: TodoTaskSD.self, TodoSubtaskSD.self, ExternalNotification.self)
        } catch {
            fatalError("Failed to create SwiftData container: \(error)")
        }
    }()
    
    private static var swiftDataContext: ModelContext {
        return swiftDataContainer.mainContext
    }

    static var externalMessagesService: ExternalNotificationService {
        return ExternalNotificationService(modelContext: swiftDataContext)
    }
    
    static var taskService: Any {
        switch sharedType {
        case .coreData:
            return CDTaskService(context: PersistenceController.shared.container.viewContext)
        case .realm:
            return RealmTaskService()
        case .swiftData:
            return SDTaskService(modelContext: swiftDataContext)
        }
    }
    
    static var subtaskService: Any {
        switch sharedType {
        case .coreData:
            return CDSubtaskService(context: PersistenceController.shared.container.viewContext)
        case .realm:
            return RealmSubtasksService()
        case .swiftData:
            return SDSubtaskService(modelContext: swiftDataContext)
        }
    }
}
