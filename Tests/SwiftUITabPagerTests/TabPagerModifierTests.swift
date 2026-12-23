import XCTest
import SwiftUI
import SwiftUITabPager

private struct Item: Identifiable, Equatable {
    let id: String
}

// MARK: - Style Modifiers

/// Imports the module without @testable — these must be reachable by users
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
