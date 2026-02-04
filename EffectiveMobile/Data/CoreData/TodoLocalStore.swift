import Foundation
import CoreData

final class TodoLocalStore {

    private let stack: CoreDataStack

    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }

    func fetchAll(completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
                let cds = try ctx.fetch(req)
                completion(.success(cds.map(TodoCoreDataMapper.toDomain)))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func search(query: String, completion: @escaping (Result<[TodoItem], Error>) -> Void) {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return fetchAll(completion: completion) }

        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
                req.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                    NSPredicate(format: "title CONTAINS[cd] %@", q),
                    NSPredicate(format: "details CONTAINS[cd] %@", q)
                ])
                let cds = try ctx.fetch(req)
                completion(.success(cds.map(TodoCoreDataMapper.toDomain)))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func create(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let cd = CDTodo(context: ctx)
                TodoCoreDataMapper.fill(cd, from: item)
                try ctx.save()
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func update(_ item: TodoItem, completion: @escaping (Result<Void, Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                req.fetchLimit = 1
                req.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)
                let found = try ctx.fetch(req).first
                guard let cd = found else {
                    completion(.failure(NSError(domain: "Todo", code: 404)))
                    return
                }
                TodoCoreDataMapper.fill(cd, from: item)
                try ctx.save()
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func delete(id: UUID, completion: @escaping (Result<Void, Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                req.fetchLimit = 1
                req.predicate = NSPredicate(format: "id == %@", id as CVarArg)
                if let cd = try ctx.fetch(req).first {
                    ctx.delete(cd)
                    try ctx.save()
                }
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func isEmpty(completion: @escaping (Result<Bool, Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                req.fetchLimit = 1
                let count = try ctx.count(for: req)
                completion(.success(count == 0))
            } catch {
                completion(.failure(error))
            }
        }
    }

    func upsertMany(_ items: [TodoItem], completion: @escaping (Result<Void, Error>) -> Void) {
        let ctx = stack.newBackgroundContext()
        ctx.perform {
            do {
                for item in items {
                    let req: NSFetchRequest<CDTodo> = CDTodo.fetchRequest()
                    req.fetchLimit = 1
                    req.predicate = NSPredicate(format: "id == %@", item.id as CVarArg)
                    let cd = (try ctx.fetch(req).first) ?? CDTodo(context: ctx)
                    TodoCoreDataMapper.fill(cd, from: item)
                }
                try ctx.save()
                completion(.success(()))
            } catch {
                completion(.failure(error))
            }
        }
    }
}
