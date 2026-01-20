//
//  AppContainer.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 17.01.2026.
//

import Foundation
final class AppContainer {
    lazy var apiClient: APIClientMananing = APIClient()
    lazy var localStorage: LocalStorageProtocol = LocalStorage()
    lazy var bookmarkUserStore: BookmarkUserStoreProtocol = BookmarkUserStore(localStoragde: localStorage)
    
    func createUserlistViewModel() -> UserListViewModel {
        return UserListViewModel(apiClient: apiClient, localStorageManager: bookmarkUserStore)
    }
    
    func createBookmarksViewModel() -> BookmarksViewModel {
        return BookmarksViewModel(localStorageManager: bookmarkUserStore)
    }
    
    func createUserDetailsViewModel(user: User) -> UserDetailViewModel {
        return UserDetailViewModel(user: user, localStorageManager: bookmarkUserStore)
    }
}
