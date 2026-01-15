//
//  User.swift
//  VoiceNineteen
//
//  User model
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let email: String
    let name: String
    var createdAt: Date = Date()

    enum CodingKeys: String, CodingKey {
        case id
        case email
        case name
        case createdAt
    }
}
