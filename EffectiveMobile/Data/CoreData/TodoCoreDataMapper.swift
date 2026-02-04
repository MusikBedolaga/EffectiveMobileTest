import Foundation
import CoreData

enum TodoCoreDataMapper {

    static func toDomain(_ cd: CDTodo) -> TodoItem {
        TodoItem(
            id: cd.id ?? UUID(),
            remoteId: cd.remoteId == 0 ? nil : Int(cd.remoteId),
            title: cd.title ?? "",
            details: cd.details,
            createdAt: cd.createdAt ?? Date(),
            isDone: cd.isDone
        )
    }

    static func fill(_ cd: CDTodo, from item: TodoItem) {
        cd.id = item.id
        cd.remoteId = item.remoteId.map(Int64.init) ?? 0
        cd.title = item.title
        cd.details = item.details
        cd.createdAt = item.createdAt
        cd.isDone = item.isDone
    }
}
