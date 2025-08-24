// package FillEntityMapper.swift

import Foundation

public struct SecondCategory {
    public var id: UUID?
    public var masterCategoryId: UUID?
    public var name: String
    public var code: String
    public var description: String?
}

public struct SecondCategoryUIState {
    public var id: UUID?
    public var masterCategoryId: UUID?
    public var name: String
    public var code: String
    public var description: String?
}

public enum FillEntityMapper {
    public static func toDomainFromUI(_ ui: SecondCategoryUIState) -> SecondCategory {
        let trimmedName = ui.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCode = ui.code.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDescription = ui.description?.trimmingCharacters(in: .whitespacesAndNewlines)
        return SecondCategory(
            id: ui.id,
            masterCategoryId: ui.masterCategoryId,
            name: trimmedName,
            code: trimmedCode,
            description: trimmedDescription
        )
    }

    public static func toUIFromDomain(_ domain: SecondCategory) -> SecondCategoryUIState {
        return SecondCategoryUIState(
            id: domain.id,
            masterCategoryId: domain.masterCategoryId,
            name: domain.name,
            code: domain.code,
            description: domain.description
        )
    }

    public static func validateUI(_ ui: SecondCategoryUIState) -> [String] {
        var errors: [String] = []
        
        if ui.masterCategoryId == nil {
            errors.append("Master category is required.")
        }
        
        let name = ui.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            errors.append("Name is required.")
        }
        
        let code = ui.code.trimmingCharacters(in: .whitespacesAndNewlines)
        if code.isEmpty {
            errors.append("Code is required.")
        }
        
        return errors
    }
}