//
//  UserListViewModel.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 3.10.2025.
//

import Foundation
protocol UserListViewModelProtocol: AnyObject {
    func updateList(with users: [User])
    func addNewUsers(with newUsers: [User])
    func changedUserBookmarkStatus(for user: User, in indexPath: IndexPath)
    func didFail(with error: String)
}

enum UserListRoute {
    case userDetail(User)
}

final class UserListViewModel {
    var onRoute: ((UserListRoute) -> Void)?
    private var apiClient: APIClientMananing
    private var localStorageManager: LocalStorageManaging
    private var users = [User]()
    private var filteredUsers = [User]()
    private var currentPage: Int = 1
    private var loadingMore: Bool = false
    private var isSearching: Bool = false
    
    weak var delegate: UserListViewModelProtocol?
    
    
    init(apiClient: APIClientMananing, localStorageManager: LocalStorageManaging) {
        self.apiClient = apiClient
        self.localStorageManager = localStorageManager
        setupObservers()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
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
    
    func getUser(for indexPath: IndexPath) -> User {
        isSearching ? filteredUsers[indexPath.row] :  users[indexPath.row]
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
        localStorageManager.manageUserBookMark(for: user)
    }
    
    func isBookmarked(for indexPath: IndexPath) -> Bool {
        localStorageManager.userExists(for: isSearching ? filteredUsers[indexPath.row] :  users[indexPath.row])
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleBookmarkStatusChange(_:)),
            name: .userBookmarkStatusChanged,
            object: nil
        )
    }
    
    func didSelectUser(with user: User) {
        onRoute?(.userDetail(user))
    }
    
    @objc
    private func handleBookmarkStatusChange(_ notification: Notification) {
        guard let user = notification.userInfo?["user"] as? User else { return }
        if let index = users.firstIndex(where: { $0.login.uuid == user.login.uuid }) {
            users[index] = user
            let indexPath = IndexPath(row: index, section: 0)
            delegate?.changedUserBookmarkStatus(for: user, in: indexPath)
        }
    }

}
