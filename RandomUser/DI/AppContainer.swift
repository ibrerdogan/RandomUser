//
//  AppContainer.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 17.01.2026.
//

import Foundation
final class AppContainer {
    lazy var apiClient: APIClientMananing = APIClient()
    lazy var localStoragre: LocalStorageManaging = LocalStorageManager()
    
    func createUserlistViewModel() -> UserListViewModel {
        return UserListViewModel(apiClient: apiClient, localStorageManager: localStoragre)
    }
    
    func createBookmarksViewModel() -> BookmarksViewModel {
        return BookmarksViewModel(localStorageManager: localStoragre)
    }
    
    func createUserDetailsViewModel(user: User) -> UserDetailViewModel {
        return UserDetailViewModel(user: user, localStorageManager: localStoragre)
    }
}
