//
//  BookmarkUserStore.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 20.01.2026.
//

import Foundation
import Combine

protocol BookmarkUserStoreProtocol: AnyObject {
    var bookmarkedUsersPublisher: AnyPublisher<[User], Never> { get }
    func userIsBookmarked(_ user: User) -> Bool
    func toggleBookmark(for user: User)
    func getBookmarkedUserCount() -> Int
    func getBookmarkedUser(for index: Int) -> User
}

final class BookmarkUserStore: BookmarkUserStoreProtocol {
   @Published private(set) var bookmarkedUsers: [User]
    
    var bookmarkedUsersPublisher: AnyPublisher<[User], Never> {
        $bookmarkedUsers.eraseToAnyPublisher()
    }
    var localStoragde: LocalStorageProtocol
    
    init(localStoragde: LocalStorageProtocol) {
        self.localStoragde = localStoragde
        self.bookmarkedUsers = localStoragde.fetchAllBookmarkUsers()
    }
    
    func toggleBookmark(for user: User) {
        if bookmarkedUsers.contains(where: {$0.login.uuid == user.login.uuid}) {
            removeUserFromBookmarks(user)
        } else {
            addUserToBookbarks(user)
        }
    }
    
    func userIsBookmarked(_ user: User) -> Bool {
        bookmarkedUsers.contains(where: {$0.login.uuid == user.login.uuid})
    }
    
    func getBookmarkedUserCount() -> Int {
        bookmarkedUsers.count
    }
    
    func getBookmarkedUser(for index: Int) -> User {
        bookmarkedUsers[index]
    }
    
    private func addUserToBookbarks(_ user: User) {
        bookmarkedUsers.append(user)
        localStoragde.saveBookmarkUser(user)
    }
    
    private func removeUserFromBookmarks(_ user: User) {
        bookmarkedUsers.removeAll { $0.login.uuid == user.login.uuid }
        localStoragde.removeBookmarkUser(user)
    }
    
}
