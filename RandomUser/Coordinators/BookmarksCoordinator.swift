//
//  BookmarksCoordinator.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 2.10.2025.
//

import Foundation
import UIKit

class BookmarksCoordinator: Coordinator {
    var navigationController: UINavigationController
    private var container: AppContainer
    
    init(navigationController: UINavigationController, container: AppContainer) {
        self.navigationController = navigationController
        self.container = container
    }
    
    func start() {
        let viewModel = container.createBookmarksViewModel()
        let vc = BookmarksViewController(viewModel: viewModel)
        viewModel.onRoute = { [weak self] user in
            guard let strongSelf = self else {return}
            switch user {
            case .userDetail(let user):
                strongSelf.showUserDetail(user: user)
            }
        }
        navigationController.pushViewController(vc, animated: false)
    }
    
    private func showUserDetail(user: User) {
        let viewModel = container.createUserDetailsViewModel(user: user)
        let detailVC = UserDetailViewController(viewModel: viewModel)
        detailVC.hidesBottomBarWhenPushed = true
        navigationController.pushViewController(detailVC, animated: true)
    }
}
