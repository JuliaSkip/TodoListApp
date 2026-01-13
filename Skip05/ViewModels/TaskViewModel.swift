//
//  TaskViewModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import SwiftUI
import Combine

@MainActor
class TasksViewModel: ObservableObject {
    
    static let shared = TasksViewModel()
    @Published var tasks: [Any] = []
    private var taskService: Any
    private let keychain = KeychainService()
    
    init() {
        self.taskService = DatabaseManager.taskService
        fetchTasks()
    }
    
    func toggleNotification(for task: Any, enabled: Bool) {
        guard let dueDate = getTaskDueDate(task) else { return }
        let name = getTaskName(task)
        let id = "\(name)_\(dueDate.timeIntervalSince1970)"
        
        if enabled {
            LocalNotificationService.shared.scheduleNotification(id: id, title: name, date: dueDate)
        } else {
            LocalNotificationService.shared.cancelNotification(id: id)
        }
        
        switch DatabaseManager.sharedType {
        case .coreData:
            if let t = task as? TodoTask {
                if let service = taskService as? CDTaskService {
                    t.isNotificationEnabled = enabled
                    service.updateNotification(entity: t)
                }
            }
        case .realm:
            if let t = task as? TodoTaskR {
                if let service = taskService as? RealmTaskService {
                    t.isNotificationEnabled = enabled
                    service.updateNotification(entity: t)
                }
            }
        case .swiftData:
            if let t = task as? TodoTaskSD {
                if let service = taskService as? SDTaskService {
                    t.isNotificationEnabled = enabled
                    service.updateNotification(entity: t)
                }
            }
        }
    }
    
    func fetchTasks() {
        switch DatabaseManager.sharedType {
        case .coreData:
            if let service = taskService as? CDTaskService {
                self.tasks = service.fetchAll()
            }
        case .realm:
            if let service = taskService as? RealmTaskService {
                self.tasks = service.fetchAll()
            }
        case .swiftData:
            if let service = taskService as? SDTaskService {
                self.tasks = service.fetchAll()
            }
        }
    }
    
    
    func addTask(name: String, dueDate: Date, isHidden: Bool = false) {
        switch DatabaseManager.sharedType {
        case .coreData:
            if let service = taskService as? CDTaskService {
                let task = TodoTask(context: PersistenceController.shared.container.viewContext)
                task.dueDate = dueDate
                task.isDone = false
                task.isHidden = isHidden
                
                if isHidden{
                    keychain.saveTaskText(for: "secret\(ISO8601DateFormatter().string(from: dueDate))", name)
                    task.name = "secret"
                }else{
                    task.name = name
                }
                service.save(entity: task)
            }
        case .realm:
            if let service = taskService as? RealmTaskService {
                let task = TodoTaskR(name: name, dueDate: dueDate, isHidden: isHidden)
                
                if isHidden{
                    keychain.saveTaskText(for: "secret\(ISO8601DateFormatter().string(from: dueDate))", name)
                    task.name = "secret"
                }else{
                    task.name = name
                }
                service.save(entity: task)
            }
        case .swiftData:
            if let service = taskService as? SDTaskService {
                let task = TodoTaskSD(name: name, dueDate: dueDate, isHidden: isHidden)
                
                if isHidden{
                    keychain.saveTaskText(for: "secret\(ISO8601DateFormatter().string(from: dueDate))", name)
                    task.name = "secret"
                }else{
                    task.name = name
                }
                service.save(entity: task)
            }
        }
        fetchTasks()
    }
    
    func deleteTask(task: Any) {
        switch DatabaseManager.sharedType {
        case .coreData:
            if let service = taskService as? CDTaskService, let t = task as? TodoTask {
                toggleNotification(for: t, enabled: false)
                service.delete(entity: t)
            }
        case .realm:
            if let service = taskService as? RealmTaskService, let t = task as? TodoTaskR {
                toggleNotification(for: t, enabled: false)
                service.delete(entity: t)
            }
        case .swiftData:
            if let service = taskService as? SDTaskService, let t = task as? TodoTaskSD {
                toggleNotification(for: t, enabled: false)
                service.delete(entity: t)
            }
        }
        fetchTasks()
    }
    
    func toggleDone(task: Any) {
        switch DatabaseManager.sharedType {
        case .coreData:
            if let service = taskService as? CDTaskService, let t = task as? TodoTask {
                service.update(entity: t)
                if t.isDone{
                    toggleNotification(for: t, enabled: false)
                }
            }
        case .realm:
            if let service = taskService as? RealmTaskService, let t = task as? TodoTaskR {
                service.update(entity: t)
                if t.isDone{
                    toggleNotification(for: t, enabled: false)
                }
            }
            
        case .swiftData:
            if let service = taskService as? SDTaskService, let t = task as? TodoTaskSD {
                service.update(entity: t)
                if t.isDone{
                    toggleNotification(for: t, enabled: false)
                }
            }
        }
        fetchTasks()
    }
    
    
    func getTaskName(_ task: Any) -> String {
        if let t = task as? TodoTask { return t.name ?? "Untitled Task" }
        if let t = task as? TodoTaskR { return t.name }
        if let t = task as? TodoTaskSD { return t.name }
        return "Untitled Task"
    }
    
    func getSecretTaskName(_ dueDate: Date) -> String {
        let id = "secret\(ISO8601DateFormatter().string(from: dueDate))"
        return keychain.loadTaskText(for: id) ?? "Untitled Task"
    }

    func getTaskDueDate(_ task: Any) -> Date? {
        if let t = task as? TodoTask { return t.dueDate }
        if let t = task as? TodoTaskR { return t.dueDate }
        if let t = task as? TodoTaskSD { return t.dueDate }
        return nil
    }

    func getTaskDone(_ task: Any) -> Bool {
        if let t = task as? TodoTask { return t.isDone }
        if let t = task as? TodoTaskR { return t.isDone }
        if let t = task as? TodoTaskSD { return t.isDone }
        return false
    }
    
    func getTaskNotificationEnabled(_ task: Any) -> Bool {
        if let t = task as? TodoTask { return t.isNotificationEnabled }
        if let t = task as? TodoTaskR { return t.isNotificationEnabled }
        if let t = task as? TodoTaskSD { return t.isNotificationEnabled }
        return false
    }
    
    func getTaskIsHidden(_ task: Any) -> Bool {
        if let t = task as? TodoTask { return t.isHidden }
        if let t = task as? TodoTaskR { return t.isHidden }
        if let t = task as? TodoTaskSD { return t.isHidden}
        return false
    }

    
}
