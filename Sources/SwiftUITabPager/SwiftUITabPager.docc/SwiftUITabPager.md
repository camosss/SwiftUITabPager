# ``SwiftUITabPager``

A data-driven SwiftUI tab pager, built for tab lists that come from an API and change at runtime.

## Overview

``TabPager`` builds the tab bar and the pages from an array of `Identifiable` items. Selection is bound to an item's id, and each page is cached by that id, so tabs keep their scroll position and state when items are appended, reordered or removed.

```swift
@State private var selection: String?

TabPager(selection: $selection, items: items) { item in
    ItemPage(item: item)
} label: { item, state in
    Text(item.title)
        .foregroundColor(state.isSelected ? .primary : .secondary)
}
.tabBarLayoutStyle(.scrollable)
.tabIndicatorStyle(height: 3, color: .blue)
```

> Important: Give items a stable identity from your data. An id created on the fly, such as `UUID()`, makes every update look like a new set of tabs.

## Topics

### Essentials

- ``TabPager``
- ``TabState``

### Styling the tab bar

- ``TabLayoutStyle``
- ``TabBarLayoutConfig``
- ``TabIndicatorStyle``
- ``TabBarSeparatorStyle``
