import Foundation

//  Protocol (abstraction)
protocol Printable {
    func printInfo()
}

//  Enums
enum Priority: String {
    case low = "Low", medium = "Medium", high = "High"
}
enum Status: String {
    case todo = "ToDo", done = "Done"
}

//  Main OOP Entity (class)
final class Task: Printable {
    let id: Int
    var title: String
    var desc: String
    var priority: Priority
    var status: Status

    init(id: Int, title: String, desc: String, priority: Priority, status: Status) {
        self.id = id
        self.title = title
        self.desc = desc
        self.priority = priority
        self.status = status
    }

    func printInfo() {
        print("ID: \(id) | \(title) | \(priority.rawValue) | \(status.rawValue)")
        print("   \(desc)")
    }
}

//  Manager (CRUD + logic)
final class TaskApp {
    private var tasks: [Task] = []
    private var nextId = 1

    // ---- input helpers ----
    private func ask(_ text: String) -> String {
        print(text, terminator: " ")
        return readLine()?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    private func askInt(_ text: String) -> Int? { Int(ask(text)) }

    // ---- simple validation ----
    private func nonEmpty(_ s: String) -> Bool { !s.isEmpty }

    // ---- parse helpers ----
    private func parsePriority(_ s: String) -> Priority? {
        switch s.lowercased() {
        case "low", "l": return .low
        case "medium", "m": return .medium
        case "high", "h": return .high
        default: return nil
        }
    }

    private func parseStatus(_ s: String) -> Status? {
        switch s.lowercased() {
        case "todo", "t": return .todo
        case "done", "d": return .done
        default: return nil
        }
    }

    //  Search using closure
    private func indexById(_ id: Int) -> Int? {
        tasks.firstIndex(where: { $0.id == id }) // closure
    }

    //  Closure as function parameter (important!)
    private func showWhere(_ rule: (Task) -> Bool) {
        let result = tasks.filter(rule) // closure + higher-order
        if result.isEmpty { print("No tasks found.\n"); return }
        result.forEach { $0.printInfo() } // closure
        print()
    }

    // -------------------
    // MARK: - CRUD
    // -------------------

    //  Create
    func addTask() {
        let title = ask("Title:")
        let desc  = ask("Description:")
        guard nonEmpty(title), nonEmpty(desc) else {
            print(" Title/Description cannot be empty.\n"); return
        }

        guard let pr = parsePriority(ask("Priority (low/medium/high):")) else {
            print(" Invalid priority.\n"); return
        }

        guard let st = parseStatus(ask("Status (todo/done):")) else {
            print(" Invalid status.\n"); return
        }

        tasks.append(Task(id: nextId, title: title, desc: desc, priority: pr, status: st))
        nextId += 1
        print(" Added.\n")
    }

    // Read
    func listTasks() {
        if tasks.isEmpty { print("No tasks yet.\n"); return }
        print("---- Tasks ----")
        tasks.forEach { $0.printInfo() }
        print()
    }

    // Update
    func updateTask() {
        guard let id = askInt("Enter ID to update:") else { print("❌ Invalid ID.\n"); return }
        guard let idx = indexById(id) else { print("❌ Task not found.\n"); return }

        let t = tasks[idx]
        let newTitle = ask("New title (Enter to keep):")
        if !newTitle.isEmpty { t.title = newTitle }

        let newDesc = ask("New description (Enter to keep):")
        if !newDesc.isEmpty { t.desc = newDesc }

        let prText = ask("New priority low/medium/high (Enter to keep):")
        if !prText.isEmpty, let pr = parsePriority(prText) { t.priority = pr }

        let stText = ask("New status todo/done (Enter to keep):")
        if !stText.isEmpty, let st = parseStatus(stText) { t.status = st }

        print(" Updated.\n")
    }
  // Delete
    func deleteTask() {
        guard let id = askInt("Enter ID to delete:") else { print("❌ Invalid ID.\n"); return }
        guard let idx = indexById(id) else { print("❌ Task not found.\n"); return }
        let removed = tasks.remove(at: idx)
        print("Deleted: \(removed.title)\n")
    }

    // -------------------
    // MARK: - Filter / Sort (Closures)
    // -------------------
    func filterTodo() {
        showWhere { $0.status == .todo } // closure
    }

    func sortByPriority() {
        // high > medium > low
        func rank(_ p: Priority) -> Int {
            switch p { case .low: return 1; case .medium: return 2; case .high: return 3 }
        }
        tasks.sort { rank($0.priority) > rank($1.priority) } // closure
        print(" Sorted by priority.\n")
    }

    // -------------------
    // MARK: - Menu
    // -------------------
    func run() {
        while true {
            print("""
            ==== Personal Task Tracker ====
            1) Add task
            2) List tasks
            3) Update task
            4) Delete task
            5) Filter ToDo tasks
            6) Sort by priority
            0) Exit
            """)
            let c = ask("Choose:")
            print()

            switch c {
            case "1": addTask()
            case "2": listTasks()
            case "3": updateTask()
            case "4": deleteTask()
            case "5": filterTodo()
            case "6": sortByPriority()
            case "0": return
            default: print(" Invalid option.\n")
            }
        }
    }
}

//  Start
TaskApp().run()
