//
//  CDSubtasksService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import CoreData

class CDSubtaskService: DatabaseService {    
    private let context: NSManagedObjectContext
    
    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    func fetchAll() -> [TodoSubtask] {
        let request: NSFetchRequest<TodoSubtask> = TodoSubtask.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \TodoSubtask.name, ascending: true)]
        do {
            return try context.fetch(request)
        } catch {
            print("CoreData fetch error: \(error)")
            return []
        }
    }
    
    func save(entity: TodoSubtask) {
        context.insert(entity)
        saveContext()
    }
    
    func delete(entity: TodoSubtask) {
        context.delete(entity)
        saveContext()
    }
    
    func update(entity: TodoSubtask) {
        entity.isDone.toggle()
        saveContext()
    }
    
    func updateNotification(entity: TodoSubtask) {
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
