//
//  RealmSubrasksService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 03.10.2025.
//
import RealmSwift

class RealmSubtasksService: DatabaseService {
    private var realm: Realm?

    init(){
        do {
            realm = try Realm()
        } catch {
            print("Error initializing Realm: \(error)")
        }
    }
    
    func fetchAll() -> [TodoSubtaskR] {
        guard let realm = realm else { return [] }
        return Array(realm.objects(TodoSubtaskR.self))
    }
    
    func save(entity: TodoSubtaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
            }
        }catch{
            print("Error saving Realm subtasks: \(error)")
        }
    }
    
    func save(entity: TodoSubtaskR, parent: TodoTaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
                parent.subtasks.append(entity)
            }
        }catch{
            print("Error saving Realm subtasks: \(error)")
        }
    }
    
    func delete(entity: TodoSubtaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
                realm.delete(entity)
            }
        }catch{
            print("Error deleting Realm subtasks: \(error)")
        }
    }
    
    func update(entity: TodoSubtaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
                entity.isDone.toggle()
            }
        }catch{
            print("Error updating Realm subtasks: \(error)")
        }
    }
    
    func updateNotification(entity: TodoSubtaskR) {
        guard let realm = realm else { return }
        do{
            try realm.write {
            }
        }catch{
            print("Error updating Realm subtasks: \(error)")
        }
    }
    
}

