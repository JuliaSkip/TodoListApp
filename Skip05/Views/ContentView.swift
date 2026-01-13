//
//  ContentView.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    
    @StateObject private var externalNotificationViewModel = ExternalNotificationViewModel.shared

    var notificationsNumber: Int {
        externalNotificationViewModel.notifications.filter { $0.status == .received }.count
    }
        
    var body: some View {
//        LoginView()
        TabView {
            Tab("Tasks", systemImage: "checkmark.seal.fill") {
                TasksView()
            }
            
            Tab("Incoming", systemImage: "checkmark.message.fill") {
                ExternalNotificationsView()
            }
            .badge(notificationsNumber)
            
        }
        .onAppear{
            LocalNotificationService.shared.registerForPushNotifications()
        }
    }
}

