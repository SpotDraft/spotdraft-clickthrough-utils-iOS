import Foundation

// File: ClickwrapResponseModel.swift
internal struct ClickwrapResponseModel: Decodable {
    let publicId: String?
    let agreements: [RawAgreement]?
    let settings: RawSettings?

    struct RawAgreement: Decodable {
        let id: Int
        let currentVersion: RawVersion
        let isRequired: Bool?
    }
    struct RawVersion: Decodable {
        let id: Int
        let name: String?
        let publicUrl: String?
    }
    struct RawSettings: Decodable {
        let type: String?
        let clickwrapTexts: [String]?
    }
}
