//
//  ExternalNotificationViewModel.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 12.10.2025.
//
import SwiftUI
import Combine
import SwiftData

@MainActor
class ExternalNotificationViewModel: ObservableObject {
    
    static let shared = ExternalNotificationViewModel()
    
    @Published var notifications: [ExternalNotification] = []
    private let service: ExternalNotificationService
    private var taskViewModel = TasksViewModel.shared

    init() {
        self.service = DatabaseManager.externalMessagesService
        fetchNotifications()
    }
    
    func fetchNotifications() {
        DispatchQueue.main.async {
            self.notifications = self.service.fetchAll()
        }
    }
    
    func addNotification(id: String, title: String, body: String, dueDate: Date?, status: ExternalNotification.Status) {
        let notification = ExternalNotification(
            id: id,
            title: title,
            body: body,
            dueDate: dueDate ?? Date(),
            status: status
        )
        service.save(entity: notification)
        fetchNotifications()
    }
    
    func deleteNotification(notification: ExternalNotification) {
        service.delete(entity: notification)
        fetchNotifications()
    }
    
    func deleteAll() {
        service.deleteAll()
        fetchNotifications()
    }
    
    func updateNotificationStatus(notification: ExternalNotification, status: ExternalNotification.Status) {
        notification.status = status

        if status == .declined{
            print("Task declined")
        }else{
            taskViewModel.addTask(name: notification.body, dueDate: notification.dueDate)
            taskViewModel.toggleNotification(for: taskViewModel.tasks.last!, enabled: true)
        }
        service.update()
        fetchNotifications()
    }
    
    
    func handleIncoming(userInfo: [AnyHashable: Any], actionId: String?) {
        let id = UUID().uuidString
        let aps = userInfo["aps"] as? [String: Any]
        let alert = aps?["alert"] as? [String: Any]
        
        let title = alert?["title"] as? String ?? "Без назви"
        let body = alert?["body"] as? String ?? ""
        
        var dueDate: Date? = nil
        if let dueStr = userInfo["dueDate"] as? String {
            dueDate = ISO8601DateFormatter().date(from: dueStr)
        }
               
        if let action = actionId {
            if action == "ACCEPT_ACTION" {
                addNotification(id: id, title: title, body: body, dueDate: dueDate, status: .accepted)
                taskViewModel.addTask(name: body, dueDate: dueDate ?? Date())
                taskViewModel.toggleNotification(for: taskViewModel.tasks.last!, enabled: true)
            } else if action == "DELETE_ACTION" {
                addNotification(id: id, title: title, body: body, dueDate: dueDate, status: .declined)
            }
        }else{
            addNotification(id: id, title: title, body: body, dueDate: dueDate, status: .received)
        }
    }
}
