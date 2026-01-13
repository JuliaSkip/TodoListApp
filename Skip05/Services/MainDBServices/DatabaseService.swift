//
//  DatabaseService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//
import CoreData
import SwiftUI

protocol DatabaseService {
    associatedtype Entity
    
    func fetchAll() -> [Entity]
    func save(entity: Entity)
    func delete(entity: Entity)
    func update(entity: Entity)
}
