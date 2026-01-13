//
//  SDSubTaskService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//

import SwiftData
import Foundation

class SDSubtaskService: DatabaseService {
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAll() -> [TodoSubtaskSD] {
        let descriptor = FetchDescriptor<TodoSubtaskSD>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("Error fetching subtasks: \(error)")
            return []
        }
    }
        
    func save(entity: TodoSubtaskSD) {
        modelContext.insert(entity)
        saveContext()
    }
        
    func delete(entity: TodoSubtaskSD) {
        modelContext.delete(entity)
        saveContext()
    }
        
    func update(entity: TodoSubtaskSD) {
        entity.isDone.toggle()
        saveContext()
    }
    
    func updateNotification(entity: TodoSubtaskSD) {
        saveContext()
    }
    
    func saveContext(){
        do {
            try modelContext.save()
        } catch {
            print("Error working with SwiftData subtask: \(error)")
        }
    }
    
    
}
