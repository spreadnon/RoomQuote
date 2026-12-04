//
//  AppConstants.swift
//  RoomQuote
//

import Foundation

enum LegalLinks {
    /// GitHub Pages legal page (`docs/roomquote-legal/` on main).
    static let baseURL = "https://spreadnon.github.io/RoomQuote/roomquote-legal/"
    static let privacyPolicy = URL(string: "\(baseURL)#privacy")!
    static let termsOfUse = URL(string: "\(baseURL)#terms")!
    static let support = URL(string: "\(baseURL)#support")!
}
