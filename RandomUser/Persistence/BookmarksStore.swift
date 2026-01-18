//
//  BookmarksStore.swift
//  RandomUser
//
//  Created by İbrahim Erdogan on 18.01.2026.
//

import Foundation

enum BookmarkChange {
    case added(User)
    case removed(User)
    case updated(User) // opsiyonel, istersen sadece added/removed yeter
}

protocol BookmarksStore: AnyObject {
    // Query
    func all() -> [User]
    func contains(_ user: User) -> Bool
    func userIsBookMarked(_ user: User) -> Bool

    // Mutations
    func toggle(_ user: User)

    // Observing (multicast)
    @discardableResult
    func addObserver(_ observer: BookmarksStoreObserving) -> UUID
    func removeObserver(_ id: UUID)
}

protocol BookmarksStoreObserving: AnyObject {
    func bookmarksStore(_ store: BookmarksStore, didChange change: BookmarkChange)
}

