# Changelog

Versions follow [Semantic Versioning](https://semver.org). Releases before 4.0.0 are available as [tags](https://github.com/camosss/SwiftUITabPager/tags).

## 4.2.0 (2026-12-23)

Not published to CocoaPods Trunk (read-only since 2026-12-02).

### Fixed

- Reordering the tabs, or adding or removing one in front of the selected tab, no longer flashes another page before sliding back to the selected one.
- After the order changes, swiping goes to the new neighbor instead of the page that used to be there.

### Added

- `tabBarLayoutConfig(_:)` and `tabBarSeparator(_:)` take a `TabBarLayoutConfig` and a `TabBarSeparatorStyle`, so a style can be shared between pagers. `TabBarLayoutConfig` has a public initializer.
- API documentation as a DocC catalog.

### Changed

- The package builds in Swift 6 language mode on Xcode 16 and later. The minimum is Swift 5.9 (Xcode 15).

## 4.1.2 (2026-08-12)

Documentation and sample app only.

- The sample app ships its Xcode project, so it opens straight from a clone.

## 4.1.1 (2026-08-12)

Documentation and CI only.

- The README demos are GIFs, and CI picks whichever iPhone simulator the runner provides.

## 4.1.0 (2026-08-12)

### Fixed

- Selection could go stale on iOS 15 and 16 when the selected tab was removed.
- A fixed tab bar could run off screen when a label was wider than its share. Debug builds now warn when a label cannot fit.
- Pages are given the full page area, so a background covers the whole tab.

### Changed

- The bottom safe area is filled by default. Opt out with `.contentRespectsSafeArea()`.

## 4.0.0 (2026-08-11)

### Changed

- **Breaking:** the library is renamed from TabPagerX to SwiftUITabPager, and the main view is `TabPager`.
- **Breaking:** the 2.x index-based initializer is removed in favor of `init(selection:items:content:label:)`.
- **Breaking:** `onTabChanged` delivers the selected item instead of an index, and does not fire on reorders that keep the same item selected.
- The default indicator is a visible 2pt accent-colored underline. Remove it with `.tabIndicatorStyle(.hidden)`.
- Page roots are no longer refreshed while a swipe is in flight.

### Fixed

- A preset selection shows the correct page on first render.
- `contentIgnoresSafeArea` reaches the page content.
- The indicator is clipped to the tab bar in the scrollable layout.

## 3.x

Never released. The id-based API was prepared as 3.0 and shipped as 4.0.0, together with the rename.
