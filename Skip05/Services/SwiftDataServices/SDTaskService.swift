//
//  SDTaskService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//

import Foundation
import SwiftData

class SDTaskService: DatabaseService {

    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
        
    func fetchAll() -> [TodoTaskSD] {
        let descriptor = FetchDescriptor<TodoTaskSD>(
            sortBy: [SortDescriptor(\.dueDate, order: .forward)]
        )
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching tasks from SwiftData: \(error)")
            return []
        }
    }
    
    func save(entity: TodoTaskSD) {
        modelContext.insert(entity)
        saveContext()
    }
    
    func delete(entity: TodoTaskSD) {
        modelContext.delete(entity)
        saveContext()
    }
        
    func update(entity: TodoTaskSD) {
        entity.isDone.toggle()
        for subtask in entity.subtasks {
            subtask.isDone = entity.isDone
        }
        saveContext()
    }
    
    func updateNotification(entity: TodoTaskSD) {
        saveContext()
    }
    
    func saveContext(){
        do {
            try modelContext.save()
        } catch {
            print("Error working with SwiftData task: \(error)")
        }
    }
}

