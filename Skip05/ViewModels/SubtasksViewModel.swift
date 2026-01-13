//
//  SubtasksViewModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import Foundation

@MainActor
class SubtasksViewModel: ObservableObject {
    
    @Published var subtasks: [Any] = []
    
    private var subtaskService: Any
    private var parentTask: Any
    
    init(task: Any) {
        self.parentTask = task
        self.subtaskService = DatabaseManager.subtaskService
        fetchSubtasks()
    }
    
    func toggleNotification(for task: Any, and subtask: Any, enabled: Bool) {
        guard let dueDate = getTaskDueDate(task) else { return }
        let name = getSubtaskName(subtask)
        let id = "\(name)_\(dueDate.timeIntervalSince1970)"
        
        if enabled {
            LocalNotificationService.shared.scheduleNotification(id: id, title: name, date: dueDate)
        } else {
            LocalNotificationService.shared.cancelNotification(id: id)
        }
        
        switch DatabaseManager.sharedType {
        case .coreData:
            if let s = subtask as? TodoSubtask {
                if let service = subtaskService as? CDSubtaskService {
                    s.isNotificationEnabled = enabled
                    service.updateNotification(entity: s)
                }
            }
        case .realm:
            if let s = subtask as? TodoSubtaskR {
                if let service = subtaskService as? RealmSubtasksService {
                    s.isNotificationEnabled = enabled
                    service.updateNotification(entity: s)
                }
            }
        case .swiftData:
            if let s = subtask as? TodoSubtaskSD {
                if let service = subtaskService as? SDSubtaskService {
                    s.isNotificationEnabled = enabled
                    service.updateNotification(entity: s)
                }
            }
        }
    }
    
    func fetchSubtasks() {
        switch DatabaseManager.sharedType {
        case .coreData:
            if let service = subtaskService as? CDSubtaskService,
               let task = parentTask as? TodoTask {
                self.subtasks = service.fetchAll().filter { $0.task == task }
            }
            
        case .realm:
            if let service = subtaskService as? RealmSubtasksService,
               let task = parentTask as? TodoTaskR {
                self.subtasks = service.fetchAll().filter { $0.task.first?._id == task._id }
            }
        case .swiftData:
            if let service = DatabaseManager.subtaskService as? SDSubtaskService,
               let task = parentTask as? TodoTaskSD {
                self.subtasks = service.fetchAll().filter { $0.task.id == task.id }
            }
            
        }
    }
        
        func addSubtask(name: String) {
            switch DatabaseManager.sharedType {
            case .coreData:
                if let service = subtaskService as? CDSubtaskService, let t = parentTask as? TodoTask {
                    let subtask = TodoSubtask(context: PersistenceController.shared.container.viewContext)
                    subtask.name = name
                    subtask.isDone = false
                    subtask.task = t
                    service.save(entity: subtask)
                }
            case .realm:
                if let service = subtaskService as? RealmSubtasksService, let t = parentTask as? TodoTaskR {
                    let subtask = TodoSubtaskR(name: name)
                    service.save(entity: subtask, parent: t)
                }
            case .swiftData:
                if let service = DatabaseManager.subtaskService as? SDSubtaskService, let t = parentTask as? TodoTaskSD {
                    let subtask = TodoSubtaskSD(name: name, task: t)
                    service.save(entity: subtask)
                }
            }
            fetchSubtasks()
        }
        
        func toggleDone(subtask: Any) {
            switch DatabaseManager.sharedType {
            case .coreData:
                if let service = subtaskService as? CDSubtaskService, let s = subtask as? TodoSubtask, let t = parentTask as? TodoTask{
                    service.update(entity: s)
                    if s.isDone{
                        toggleNotification(for: t, and: s, enabled: false)
                    }
                }
            case .realm:
                if let service = subtaskService as? RealmSubtasksService, let s = subtask as? TodoSubtaskR, let t = parentTask as? TodoTaskR {
                    service.update(entity: s)
                    if s.isDone{
                        toggleNotification(for: t, and: s, enabled: false)
                    }
                }
                
            case .swiftData:
                if let service = DatabaseManager.subtaskService as? SDSubtaskService, let s = subtask as? TodoSubtaskSD, let t = parentTask as? TodoTaskSD {
                    service.update(entity: s)
                    if s.isDone{
                        toggleNotification(for: t, and: s, enabled: false)
                    }
                }
            }
            fetchSubtasks()
        }
        
        func deleteSubtask(subtask: Any) {
            switch DatabaseManager.sharedType {
            case .coreData:
                if let service = subtaskService as? CDSubtaskService, let s = subtask as? TodoSubtask, let t = parentTask as? TodoTask{
                    toggleNotification(for: t, and: s, enabled: false)
                    service.delete(entity: s)
                }
            case .realm:
                if let service = subtaskService as? RealmSubtasksService, let s = subtask as? TodoSubtaskR, let t = parentTask as? TodoTaskR {
                    toggleNotification(for: t, and: s, enabled: false)
                    service.delete(entity: s)
                }
            case .swiftData:
                if let service = DatabaseManager.subtaskService as? SDSubtaskService, let s = subtask as? TodoSubtaskSD, let t = parentTask as? TodoTaskSD {
                    toggleNotification(for: t, and: s, enabled: false)
                    service.delete(entity: s)
                }
            }
            fetchSubtasks()
        }
    
    func getTaskName(_ task: Any) -> String {
        if let t = task as? TodoTask { return t.name ?? "Untitled Task" }
        if let t = task as? TodoTaskR { return t.name }
        if let t = task as? TodoTaskSD { return t.name }
        return "Untitled Task"
    }
    
    func getTaskDueDate(_ task: Any) -> Date? {
        if let t = task as? TodoTask { return t.dueDate }
        if let t = task as? TodoTaskR { return t.dueDate }
        if let t = task as? TodoTaskSD { return t.dueDate }
        return nil
    }
    
    func getSubtaskName(_ subtask: Any) -> String {
        if let s = subtask as? TodoSubtask { return s.name ?? "No name" }
        if let s = subtask as? TodoSubtaskR { return s.name }
        if let s = subtask as? TodoSubtaskSD { return s.name }
        return "No name"
    }
    
    func getSubtaskDone(_ subtask: Any) -> Bool {
        if let s = subtask as? TodoSubtask { return s.isDone }
        if let s = subtask as? TodoSubtaskR { return s.isDone }
        if let s = subtask as? TodoSubtaskSD { return s.isDone }
        return false
    }
    
    
    func getSubtaskNotificationEnabled(_ subtask: Any) -> Bool {
        if let s = subtask as? TodoSubtask  { return s.isNotificationEnabled }
        if let s = subtask as? TodoSubtaskR { return s.isNotificationEnabled }
        if let s = subtask as? TodoSubtaskSD { return s.isNotificationEnabled }
        return false
    }
}
