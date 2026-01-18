//
//  LocalStorageManager.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 4.10.2025.
//

import Foundation
protocol LocalStorageManaging: AnyObject {
    func manageUserBookMark(for user: User)
    func getUsers() -> [User]
    func userExists(for user: User) -> Bool
}

final class LocalStorageManager: BookmarksStore {
    func userIsBookMarked(_ user: User) -> Bool {
        userExists(for: user)
    }
    
    private struct WeakObserver {
        weak var value: BookmarksStoreObserving?
    }
    
    private var observers: [UUID: WeakObserver] = [:]
    
    @discardableResult
    func addObserver(_ observer: BookmarksStoreObserving) -> UUID {
        let id = UUID()
        observers[id] = WeakObserver(value: observer)
        return id
    }
    
    func removeObserver(_ id: UUID) {
        observers.removeValue(forKey: id)
    }
    
    private func notify(_ change: BookmarkChange) {
        // nil olmuş observer'ları da temizle
        observers = observers.filter { $0.value.value != nil }
        for (_, weakObs) in observers {
            weakObs.value?.bookmarksStore(self, didChange: change)
        }
    }
    
    func all() -> [User] {
        getAllUsers()
    }

    func contains(_ user: User) -> Bool {
        userExists(for: user)
    }

    func toggle(_ user: User) {
        let exists = userExists(for: user)

        manageUserBookMark(for: user) // senin mevcut toggle mantığın buysa

        if exists {
            notify(.removed(user))
        } else {
            notify(.added(user))
        }
    }
    
    private let userDefaults = UserDefaults.standard
    private let usersKey = "SavedUsers"
    func manageUserBookMark(for user: User) {
        if userExists(for: user) {
            removeUser(user)
        } else {
            addUser(user)
        }
        
        NotificationCenter.default.post(
            name: .userBookmarkStatusChanged,
            object: nil,
            userInfo: ["user": user]
        )
            
    }
    
    func getAllUsers() -> [User] {
        guard let data = userDefaults.data(forKey: usersKey) else {
            return []
        }
        
        do {
            let decoder = JSONDecoder()
            let users = try decoder.decode([User].self, from: data)
            return users
        } catch {
            print("Failed to load users: \(error.localizedDescription)")
            return []
        }
    }
    
    private func saveUsers(_ users: [User]) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(users)
            userDefaults.set(data, forKey: usersKey)
            userDefaults.synchronize()
        } catch {
            print("Failed to save users: \(error.localizedDescription)")
        }
    }
    
    private func addUser(_ user: User) {
        var users = getAllUsers()
        users.append(user)
        saveUsers(users)
    }
    
    private func removeUser(_ user: User) {
        var users = getAllUsers()
        users.removeAll(where: {$0.login.uuid == user.login.uuid})
        saveUsers(users)
    }
    
    private func clearAllUsers() {
        userDefaults.removeObject(forKey: usersKey)
        userDefaults.synchronize()
    }
    
    func userExists(for user: User) -> Bool {
        let users = getAllUsers()
        return users.contains(where: { $0.login.uuid == user.login.uuid })
    }
}
