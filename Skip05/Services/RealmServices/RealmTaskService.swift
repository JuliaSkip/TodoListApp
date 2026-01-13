//
//  RealmTaskService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import Foundation
import RealmSwift

class RealmTaskService: DatabaseService {

    private var realm: Realm?

    init(){
        do {
            realm = try Realm()
            if let url = Realm.Configuration.defaultConfiguration.fileURL {
                print("Realm file path: \(url.path)")
            }
        } catch {
            print("Error initializing Realm: \(error)")
        }
    }
    
    func fetchAll() -> [TodoTaskR] {
        guard let realm = realm else { return [] }
        return Array(realm.objects(TodoTaskR.self).sorted(byKeyPath: "dueDate", ascending: true))
    }
    
    func save(entity: TodoTaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
                realm.add(entity)
            }
        }catch{
            print("Error saving Realm task: \(error)")
        }
    }
    
    func delete(entity: TodoTaskR) {
        guard let realm = realm else { return}
        do{
            try realm.write {
                realm.delete(entity.subtasks)
                realm.delete(entity)
            }
        }catch{
            print("Error deleting Realm task: \(error)")
        }
    }
    
    func update(entity: TodoTaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
                entity.isDone.toggle()
                for subtask in entity.subtasks {
                    subtask.isDone = entity.isDone
                }
            }
        }catch{
            print("Error updating Realm task: \(error)")
        }
    }
    
    func updateNotification(entity: TodoTaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
            }
        }catch{
            print("Error updating Realm task: \(error)")
        }
    }

}

