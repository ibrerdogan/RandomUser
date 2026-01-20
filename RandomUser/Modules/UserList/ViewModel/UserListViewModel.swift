//
//  UserListViewModel.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 3.10.2025.
//

import Foundation
import Combine
protocol UserListViewModelProtocol: AnyObject {
    func updateList(with users: [User])
    func addNewUsers(with newUsers: [User])
    func changedUserBookmarkStatus()
    func didFail(with error: String)
}

enum UserListRoute {
    case userDetail(User)
}

final class UserListViewModel {
    var onRoute: ((UserListRoute) -> Void)?
    private var cancellable = Set<AnyCancellable>()
    private var apiClient: APIClientMananing
    private var localStorageManager: BookmarkUserStoreProtocol
    private var users = [User]()
    private var filteredUsers = [User]()
    private var currentPage: Int = 1
    private var loadingMore: Bool = false
    private var isSearching: Bool = false
    
    weak var delegate: UserListViewModelProtocol?
    
    
    init(apiClient: APIClientMananing, localStorageManager: BookmarkUserStoreProtocol) {
        self.apiClient = apiClient
        self.localStorageManager = localStorageManager
        setupObservers()
    }
    
    deinit {
        cancellable.removeAll()
    }
    
    func fetchUsers() async {
        debugPrint("fetching")
        do {
            let response: RandomUserResponseModel = try await apiClient.request(endpoint: .randomUsers(page: currentPage, results: 25))
            updateView(with: response.results)
        } catch {
            delegate?.didFail(with: error.localizedDescription)
            print("Error: \(error.localizedDescription)")
        }
    }
    
    private func updateView(with users: [User]) {
        self.users.append(contentsOf: users)
        if currentPage == 1 {
            delegate?.updateList(with: users)
        } else {
            delegate?.addNewUsers(with: users)
        }
        currentPage += 1
        
    }
    
    func checkCanLoadMore() -> Bool {
        !loadingMore && !isSearching
    }
    
    func completedLoadingMore() {
        loadingMore = false
    }
    
    func loadMoreUsers() async {
        loadingMore = true
        await fetchUsers()
    }
    
    func getUserCount() -> Int {
        isSearching ? filteredUsers.count : users.count
    }
    
    func getUser(for index: Int) -> User {
        isSearching ? filteredUsers[index] :  users[index]
    }
    
    func setMakingSearch(isSearching: Bool) {
        if !isSearching {
            filteredUsers.removeAll()
            delegate?.updateList(with: users)
        }
        self.isSearching = isSearching
    }
    
    func searchgingIsProgress() -> Bool {
        isSearching
    }
    
    func searchForName(for searchText: String) {
        filteredUsers = users.filter {
            ($0.name.first + " " + $0.name.last)
                .lowercased()
                .contains(searchText.lowercased())
        }
        delegate?.updateList(with: filteredUsers)
    }
    
    func manageUserBookMark(for user: User) {
        localStorageManager.toggleBookmark(for: user)
    }
    
    func isBookmarked(for index: Int) -> Bool {
        localStorageManager.userIsBookmarked(isSearching ? filteredUsers[index] :  users[index])
    }
    
    private func setupObservers() {
        localStorageManager.bookmarkedUsersPublisher.sink { [weak self] user in
            guard let strongSelf = self else {return}
            strongSelf.delegate?.changedUserBookmarkStatus()
        }.store(in: &cancellable)
    }
    
    func didSelectUser(with user: User) {
        onRoute?(.userDetail(user))
    }
    
    @objc
    private func handleBookmarkStatusChange(_ notification: Notification) {
        guard let user = notification.userInfo?["user"] as? User else { return }
        if let index = users.firstIndex(where: { $0.login.uuid == user.login.uuid }) {
            users[index] = user
            //delegate?.changedUserBookmarkStatus(for: user)
        }
    }

}
