import Cardinal
public import ISO_9075_3

extension SQL {
    @frozen public enum Completion: Sendable, Hashable {
        case commit
        case rollback
    }
}

extension ISO.`9075`.`3`.Connection where Self: ~Copyable, Self: ~Escapable {
    public func savepoint<Thrown: Swift.Error>(
        _ body: () throws(Thrown) -> SQL.Completion
    ) throws(ISO.`9075`.`3`.Failure<Thrown>) {
        do throws(ISO.`9075`.`3`.Error) {
            let _: Cardinal = try execute("SAVEPOINT \(quote: "sql_scope")")
        } catch {
            throw .database(error)
        }
        let completion: SQL.Completion
        do throws(Thrown) {
            completion = try body()
        } catch {
            undo()
            throw .body(error)
        }
        do throws(ISO.`9075`.`3`.Error) {
            if completion == .rollback {
                let _: Cardinal = try execute("ROLLBACK TO SAVEPOINT \(quote: "sql_scope")")
            }
            let _: Cardinal = try execute("RELEASE SAVEPOINT \(quote: "sql_scope")")
        } catch {
            undo()
            throw .database(error)
        }
    }

    private func undo() {
        do throws(ISO.`9075`.`3`.Error) {
            let _: Cardinal = try execute("ROLLBACK TO SAVEPOINT \(quote: "sql_scope")")
            let _: Cardinal = try execute("RELEASE SAVEPOINT \(quote: "sql_scope")")
        } catch {}
    }
}
