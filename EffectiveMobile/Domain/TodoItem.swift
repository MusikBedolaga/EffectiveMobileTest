import Foundation

public struct TodoItem: Equatable {

    public let id: UUID
    public let remoteId: Int?
    public var title: String
    public var details: String?
    public let createdAt: Date
    public var isDone: Bool

    public init(
        id: UUID = UUID(),
        remoteId: Int? = nil,
        title: String,
        details: String? = nil,
        createdAt: Date = Date(),
        isDone: Bool = false
    ) {
        self.id = id
        self.remoteId = remoteId
        self.title = title
        self.details = details
        self.createdAt = createdAt
        self.isDone = isDone
    }
}
