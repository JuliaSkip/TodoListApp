//
//  AppDelegate.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 10.10.2025.
//
import SwiftUI


final class AppDelegate: NSObject, UIApplicationDelegate, ObservableObject, UNUserNotificationCenterDelegate {
    let externalNotificationViewModel = ExternalNotificationViewModel.shared
        
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil ) -> Bool {
       
        let center = UNUserNotificationCenter.current()
        
        center.delegate = self
        
        let category = acceptCategory()
        center.setNotificationCategories([category])
        
        center.requestAuthorization (
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error = error {
                print("Error: \(error)")
            }
            guard granted else { return }
        }
        return true
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data){
        let _ = deviceToken.map { String(format: "%02x", $0) }.joined()
        //print(token)
    }

    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .badge])
        //let userInfo = notification.request.content.userInfo
        //externalNotificationViewModel.handleIncoming(userInfo: userInfo, actionId: nil)
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {

        let actionId = response.actionIdentifier
        let userInfo = response.notification.request.content.userInfo

        switch actionId {
        case "ACCEPT_ACTION":
            externalNotificationViewModel.handleIncoming(userInfo: userInfo, actionId: "ACCEPT_ACTION")
        case "DELETE_ACTION":
            externalNotificationViewModel.handleIncoming(userInfo: userInfo, actionId: "DELETE_ACTION")
        case UNNotificationDefaultActionIdentifier:
            externalNotificationViewModel.handleIncoming(userInfo: userInfo, actionId: nil)
        case UNNotificationDismissActionIdentifier:
            print("User dismissed the notification")
        default:
            break
        }

        completionHandler()
    }

    private func acceptCategory() -> UNNotificationCategory {
        let accept = UNNotificationAction(identifier: "ACCEPT_ACTION", title: "Accept")
        let decline = UNNotificationAction(identifier: "DELETE_ACTION", title: "Decline")
        return UNNotificationCategory(identifier: "INBOX_CATEGORY", actions: [accept, decline], intentIdentifiers: [])
    }

}
