//
//  LocalStorage.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 20.01.2026.
//

import Foundation
protocol LocalStorageProtocol {
    func saveBookmarkUser(_ user: User)
    func removeBookmarkUser(_ user: User)
    func fetchAllBookmarkUsers() -> [User]
}

final class LocalStorage: LocalStorageProtocol {
    private let userDefaults = UserDefaults.standard
    private let usersKey = "SavedUsers"
    
    func saveBookmarkUser(_ user: User) {
        var allBookMarkedUsers = fetchAllBookmarkUsers()
        if allBookMarkedUsers.contains(where: {$0.login.uuid == user.login.uuid}) {
            return
        }
        
        allBookMarkedUsers.append(user)
        saveUsers(allBookMarkedUsers)
    }
    
    func removeBookmarkUser(_ user: User) {
        var allBookMarkedUsers = fetchAllBookmarkUsers()
        allBookMarkedUsers.removeAll(where: {$0.login.uuid == user.login.uuid})
        saveUsers(allBookMarkedUsers)
    }
    
    func fetchAllBookmarkUsers() -> [User] {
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
        } catch {
            print("Failed to save users: \(error.localizedDescription)")
        }
    }
}
