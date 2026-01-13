//
//  ExternalNotificationsView.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 12.10.2025.
//

import SwiftUI

struct ExternalNotificationsView: View {
    
    @StateObject private var externalNotificationViewModel = ExternalNotificationViewModel.shared
    
    var body: some View {
        makeExternalView()
    }
    
    @ViewBuilder
    func makeExternalView() -> some View {
        NavigationView {
            VStack {
                if (!externalNotificationViewModel.notifications.isEmpty){
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(externalNotificationViewModel.notifications) { notification in
                                makeContainer(for: notification)
                            }
                        }.padding()
                    }
                }else{
                    Spacer()
                    Text("You don't have any incoming notifications yet...")
                    Spacer()
                }
            }.navigationTitle("Incoming")
        }
    }
    
    @ViewBuilder
    func makeContainer(for notification: ExternalNotification) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(notification.body)
                        .font(.headline)
                        .foregroundColor(.black)
                    
                    Text(notification.dueDate.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.black.opacity(0.8))
                }
                Spacer()
            }
            makeActionButtons(for: notification)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(notification.status == .declined ? Color.red.opacity(0.5) : notification.status == .accepted ? Color.green.opacity(0.8) : Color.gray.opacity(0.8))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                externalNotificationViewModel.deleteNotification(notification: notification)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    
    @ViewBuilder
    func makeActionButtons(for notification: ExternalNotification) -> some View {
        if (notification.status == .received) {
            HStack(spacing: 16) {
                Button {
                    externalNotificationViewModel.updateNotificationStatus(
                        notification: notification,
                        status: .accepted
                    )
                } label: {
                    Label("Accept", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.bold())
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(8)
                        .tint(.black)
                }
                
                Button {
                    externalNotificationViewModel.updateNotificationStatus(
                        notification: notification,
                        status: .declined
                    )
                } label: {
                    Label("Decline", systemImage: "xmark.circle.fill")
                        .font(.subheadline.bold())
                        .padding(.vertical, 6)
                        .padding(.horizontal, 12)
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(8)
                        .tint(.black)
                }
            }
        }
    }
}
    
