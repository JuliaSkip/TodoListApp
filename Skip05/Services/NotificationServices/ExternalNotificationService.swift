//
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 12.10.2025.
//

import Foundation
import SwiftData

final class ExternalNotificationService {
    
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAll() -> [ExternalNotification] {
        let descriptor = FetchDescriptor<ExternalNotification>(
            sortBy: [SortDescriptor(\.dueDate, order: .forward)]
        )
        let notifications = (try? modelContext.fetch(descriptor)) ?? []
        
        return notifications.sorted {
            $0.statusSortOrder < $1.statusSortOrder
        }
    }
    
    func save(entity: ExternalNotification) {
        modelContext.insert(entity)
        update()
    }
    
    func delete(entity: ExternalNotification) {
        modelContext.delete(entity)
        update()
    }
    
    func update() {
        do {
            try modelContext.save()
        }
        catch {
            print("ExternalNotifications error:", error)
        }
    }
    
    func deleteAll() {
        do {
            let all = try modelContext.fetch(FetchDescriptor<ExternalNotification>())
            for item in all {
                modelContext.delete(item)
            }
            try modelContext.save()
        } catch {
            print("Error deleting all ExternalNotifications: \(error)")
        }
    }
    
    
}


