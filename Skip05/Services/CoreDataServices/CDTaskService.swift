//
//  CDTasksService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import CoreData

class CDTaskService: DatabaseService {
    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchAll() -> [TodoTask] {
        let request: NSFetchRequest<TodoTask> = TodoTask.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TodoTask.dueDate, ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            print("CoreData fetch error: \(error)")
            return []
        }
    }
    
    func save(entity: TodoTask) {
        context.insert(entity)
        saveContext()
    }
    
    func delete(entity: TodoTask) {
        if let subtasks = entity.subtasks as? Set<TodoSubtask> {
            for subtask in subtasks {
                context.delete(subtask)
            }
        }
        context.delete(entity)
        saveContext()
    }
    
    func update(entity: TodoTask) {
        entity.isDone.toggle()
        if let subtasks = entity.subtasks as? Set<TodoSubtask> {
            for subtask in subtasks {
                subtask.isDone = entity.isDone
            }
        }
        saveContext()
    }
    
    func updateNotification(entity: TodoTask) {
        saveContext()
    }
    
    private func saveContext() {
        do {
            try context.save()
        } catch {
            print("CoreData save error: \(error)")
        }
    }
}
