//
//  NotificationService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 10.10.2025.
//

import Foundation
import UserNotifications
import SwiftUI

final class LocalNotificationService {
    static let shared = LocalNotificationService()
    private init() {}
    
    func scheduleNotification(id: String, title: String, date: Date) {
        let content = UNMutableNotificationContent()
        content.title = "Reminder"
        content.body = title
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(date.timeIntervalSinceNow, 1), repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func registerForPushNotifications(){
        Task {
            let center = UNUserNotificationCenter.current()
            do{
                try await center.requestAuthorization(options: [.badge, .sound, .alert])
            }catch{
                print("Error: \(error)")
            }
            await MainActor.run {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
}

