import XCTest
import SwiftUI
import SwiftUITabPager

private struct Item: Identifiable, Equatable {
    let id: String
}

// MARK: - Style Modifiers

/// Imports the module without @testable — these must be reachable by users
@MainActor
final class StyleModifierTests: XCTestCase {

    func test_styleValuesAndParameters_configureTheSamePager() {
        let pager = TabPager(selection: .constant("a"), items: [Item(id: "a")]) { _ in
            Text("page")
        } label: { item, _ in
            Text(item.id)
        }

        XCTAssertEqual(
            String(describing: pager.tabBarLayoutConfig(TabBarLayoutConfig(buttonSpacing: 8, sidePadding: 12))),
            String(describing: pager.tabBarLayoutConfig(buttonSpacing: 8, sidePadding: 12))
        )
        XCTAssertEqual(
            String(describing: pager.tabBarSeparator(TabBarSeparatorStyle(color: .red, height: 2))),
            String(describing: pager.tabBarSeparator(color: .red, height: 2))
        )
        XCTAssertNotEqual(
            String(describing: pager.tabBarSeparator(.none)),
            String(describing: pager.tabBarSeparator())
        )
    }
}

// MARK: - onTabChanged

@MainActor
final class OnTabChangedTests: XCTestCase {

    private final class Model: ObservableObject {
        @Published var selection: String?
        @Published var items = [Item(id: "a"), Item(id: "b"), Item(id: "c")]
        var changes: [String] = []

        init(selection: String?) {
            self.selection = selection
        }
    }

    private struct Host: View {
        @ObservedObject var model: Model

        var body: some View {
            TabPager(selection: $model.selection, items: model.items) { item in
                Text(item.id)
            } label: { item, _ in
                Text(item.id)
            }
            .onTabChanged { model.changes.append($0.id) }
        }
    }

    private var window: UIWindow?

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
    }

    private func show(_ model: Model) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIHostingController(rootView: Host(model: model))
        window.makeKeyAndVisible()
        self.window = window
        settle()
    }

    private func settle() {
        window?.layoutIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    }

    func test_nilSelection_reportsAutomaticallySelectedFirstItem() {
        let model = Model(selection: nil)
        show(model)

        XCTAssertEqual(model.selection, "a")
        XCTAssertEqual(model.changes, ["a"])
    }

    func test_presetSelection_reportsOnlyLaterChanges() {
        let model = Model(selection: "b")
        show(model)
        XCTAssertEqual(model.changes, [])

        model.selection = "c"
        settle()
        XCTAssertEqual(model.changes, ["c"])
    }

    func test_reorder_isNotReported() {
        let model = Model(selection: "b")
        show(model)

        model.items.reverse()
        settle()

        XCTAssertEqual(model.selection, "b")
        XCTAssertEqual(model.changes, [])
    }
}
