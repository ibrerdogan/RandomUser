//
//  BookmarksViewModel.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 4.10.2025.
//

import Foundation

enum BookmarkRoute {
    case userDetail(User)
}
protocol BookmarksViewModelProtocol: AnyObject {
    func updateUI()
}

final class BookmarksViewModel {
    var onRoute: ((BookmarkRoute) -> ())?
    weak var delegate: BookmarksViewModelProtocol?
    private var localStorageManager: LocalStorageManaging
    init(localStorageManager: LocalStorageManaging) {
        self.localStorageManager = localStorageManager
        setupObservers()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func getUserCount() -> Int {
        localStorageManager.getUsers().count
    }
    
    func getUser(for indexPath: IndexPath) -> User{
        localStorageManager.getUsers()[indexPath.row]
    }
    
    func manageUserBookMark(for user: User) {
        localStorageManager.manageUserBookMark(for: user)
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleBookmarkStatusChange(_:)),
            name: .userBookmarkStatusChanged,
            object: nil
        )
    }
    
    @objc
    private func handleBookmarkStatusChange(_ notification: Notification) {
        delegate?.updateUI()
    }
}
