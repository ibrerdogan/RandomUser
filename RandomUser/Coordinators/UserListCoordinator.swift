//
//  UserListCoordinator.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 2.10.2025.
//

import Foundation
import UIKit

class UserListCoordinator: Coordinator {
    var navigationController: UINavigationController
    private var container: AppContainer
    
    init(navigationController: UINavigationController, container: AppContainer) {
        self.navigationController = navigationController
        self.container = container
    }
    
    func start() {
        let viewModel = container.createUserlistViewModel()
        let vc = UserListViewController(viewModel: viewModel)
        vc.viewModel.coordinator = self
        navigationController.pushViewController(vc, animated: false)
    }
    
    func showUserDetail(with user: User) {
        let viewModel = container.createUserDetailsViewModel(user: user)
        let detailVC = UserDetailViewController(viewModel: viewModel)
        detailVC.hidesBottomBarWhenPushed = true
        navigationController.pushViewController(detailVC, animated: true)
    }
}
