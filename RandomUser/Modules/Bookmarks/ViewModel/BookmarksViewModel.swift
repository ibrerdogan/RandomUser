//
//  BookmarksViewModel.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 4.10.2025.
//

import Foundation
import Combine
enum BookmarkRoute {
    case userDetail(User)
}
protocol BookmarksViewModelProtocol: AnyObject {
    func updateUI()
}

final class BookmarksViewModel {
    private var cancellable = Set<AnyCancellable>()
    var onRoute: ((BookmarkRoute) -> ())?
    weak var delegate: BookmarksViewModelProtocol?
    private var localStorageManager: BookmarkUserStoreProtocol
    init(localStorageManager: BookmarkUserStoreProtocol) {
        self.localStorageManager = localStorageManager
        setupObservers()
    }
    
    deinit {
        cancellable.removeAll()
    }
    
    func getUserCount() -> Int {
        localStorageManager.getBookmarkedUserCount()
    }
    
    func getUser(for index: Int) -> User{
        localStorageManager.getBookmarkedUser(for: index)
    }
    
    func manageUserBookMark(for user: User) {
        localStorageManager.toggleBookmark(for: user)
    }
    
    private func setupObservers() {
        localStorageManager.bookmarkedUsersPublisher.sink { [weak self] user in
            self?.delegate?.updateUI()
        }.store(in: &cancellable)
    }
    
    @objc
    private func handleBookmarkStatusChange(_ notification: Notification) {
        delegate?.updateUI()
    }
}
