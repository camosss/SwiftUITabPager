import UIKit
import SwiftUI

class PageTabViewController<Content: View>: UIPageViewController,
                                                    UIPageViewControllerDataSource,
                                                    UIPageViewControllerDelegate {

    // Caches each tab's content keyed by item id, so state survives
    // when items are appended or reordered
    private var viewControllersCache: [AnyHashable: UIHostingController<Content>] = [:]

    private var content: (Int) -> Content
    private(set) var itemIDs: [AnyHashable]

    var tabCount: Int { itemIDs.count }

    var selectedIndex: Int = 0

    // Callback to notify parent of selected index change
    var onIndexChanged: ((Int) -> Void)?
    var onScrollProgressChanged: ((CGFloat) -> Void)?

    private var isProgrammaticTransition = false
    private var scrollViewObservation: NSKeyValueObservation?
    private(set) var isSwipeEnabled: Bool

    // Internal paging scroll view of UIPageViewController
    private var pageScrollView: UIScrollView? {
        view.subviews.compactMap { $0 as? UIScrollView }.first
    }

    init(
        content: @escaping (Int) -> Content,
        itemIDs: [AnyHashable],
        isSwipeEnabled: Bool,
        initialIndex: Int = 0
    ) {
        self.content = content
        self.itemIDs = itemIDs
        self.isSwipeEnabled = isSwipeEnabled

        super.init(
            transitionStyle: .scroll,
            navigationOrientation: .horizontal,
            options: nil
        )

        self.dataSource = self
        self.delegate = self

        if !itemIDs.isEmpty {
            // The first setViewControllers must use the preset index —
            // assigning selectedIndex after init leaves page 0 on screen
            // because updateIndex(to:) early-returns on an equal index
            selectedIndex = min(max(initialIndex, 0), itemIDs.count - 1)
            let initialVC = getViewController(at: selectedIndex)
            setViewControllers([initialVC], direction: .forward, animated: false)
        }

        if !isSwipeEnabled {
            pageScrollView?.isScrollEnabled = false
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupScrollViewObservation()
    }

    // Allows toggling swipe at runtime via the contentSwipeEnabled modifier
    func updateSwipeEnabled(_ enabled: Bool) {
        guard enabled != isSwipeEnabled else { return }
        isSwipeEnabled = enabled
        pageScrollView?.isScrollEnabled = enabled
    }

    private func setupScrollViewObservation() {
        guard let scrollView = pageScrollView else { return }

        scrollViewObservation = scrollView.observe(\.contentOffset, options: [.new]) { [weak self] scrollView, _ in
            // UIKit moves the offset on the main thread, KVO just cannot say so
            MainActor.assumeIsolated {
                self?.reportScrollProgress(of: scrollView)
            }
        }
    }

    private func reportScrollProgress(of scrollView: UIScrollView) {
        guard !isProgrammaticTransition else { return }
        let width = scrollView.frame.width
        guard width > 0 else { return }
        let progress = (scrollView.contentOffset.x - width) / width
        onScrollProgressChanged?(min(max(progress, -1), 1))
    }

    // Reverse lookup of a cached view controller's index
    private func index(of viewController: UIViewController) -> Int? {
        guard let id = viewControllersCache.first(where: { $0.value == viewController })?.key else { return nil }
        return itemIDs.firstIndex(of: id)
    }

    // Lazily loads and caches tab content
    // On cache hit the root view is refreshed so pages entering the screen
    // always reflect the latest data
    private func getViewController(at index: Int) -> UIHostingController<Content> {
        let id = itemIDs[index]

        if let cached = viewControllersCache[id] {
            cached.rootView = content(index)
            return cached

        } else {
            let vc = UIHostingController(rootView: content(index))
            viewControllersCache[id] = vc
            return vc
        }
    }

    // Refreshes the visible page and its neighbors only — pages further away
    // are refreshed lazily via getViewController when they come back on screen
    private func refreshRootViews(around index: Int) {
        for target in (index - 1)...(index + 1) {
            guard target >= 0, target < itemIDs.count else { continue }
            viewControllersCache[itemIDs[target]]?.rootView = content(target)
        }
    }

    func updateTabData(itemIDs: [AnyHashable], content: @escaping (Int) -> Content) {
        let oldIDs = self.itemIDs
        self.content = content
        self.itemIDs = itemIDs

        guard oldIDs != itemIDs else {
            refreshRootViews(around: selectedIndex)
            return
        }

        // Drop cache entries whose item disappeared, keep state for surviving ids
        let newIDSet = Set(itemIDs)
        viewControllersCache = viewControllersCache.filter { newIDSet.contains($0.key) }

        guard !itemIDs.isEmpty else {
            selectedIndex = 0
            return
        }

        // Follow the selected item to its new position — reusing the old index
        // would flash whichever item landed there. Clamp only when it is gone
        let oldNeighbors = neighborIDs(of: selectedIndex, in: oldIDs)
        let clamped = min(max(selectedIndex, 0), itemIDs.count - 1)
        if oldIDs.indices.contains(selectedIndex),
           let moved = itemIDs.firstIndex(of: oldIDs[selectedIndex]) {
            selectedIndex = moved
        } else {
            selectedIndex = clamped
        }

        let target = getViewController(at: selectedIndex)
        // UIPageViewController keeps the neighbors it already asked for. Setting
        // the page again, even the same one, makes it ask for them anew —
        // otherwise the next swipe lands on a neighbor from the old order
        if viewControllers?.first !== target
            || oldNeighbors != neighborIDs(of: selectedIndex, in: itemIDs) {
            setViewControllers([target], direction: .forward, animated: false)
        }
    }

    // Ids right before and after the given index, nil past either end
    private func neighborIDs(of index: Int, in ids: [AnyHashable]) -> [AnyHashable?] {
        [index - 1, index + 1].map { ids.indices.contains($0) ? ids[$0] : nil }
    }

    // Handles programmatic page transitions
    func updateIndex(to newIndex: Int) {
        guard newIndex != selectedIndex,
              newIndex >= 0,
              newIndex < tabCount
        else { return }

        isProgrammaticTransition = true

        // Deferred one tick — updateIndex runs inside updateUIViewController and
        // writing SwiftUI state synchronously during a view update is undefined behavior
        DispatchQueue.main.async { [weak self] in
            self?.onScrollProgressChanged?(0)
        }

        let direction: NavigationDirection = (newIndex > selectedIndex) ? .forward : .reverse
        let nextVC = getViewController(at: newIndex)

        setViewControllers(
            [nextVC],
            direction: direction,
            animated: isSwipeEnabled
        ) { [weak self] _ in
            self?.isProgrammaticTransition = false
        }
        selectedIndex = newIndex
    }

    // MARK: - PageView DataSource
    // Neighbors are resolved from the passed view controller, not selectedIndex —
    // during fast successive swipes the data source is asked before selectedIndex syncs
    func pageViewController(
        _: UIPageViewController,
        viewControllerBefore viewController: UIViewController
    ) -> UIViewController? {

        guard let index = index(of: viewController), index > 0 else { return nil }
        return getViewController(at: index - 1)
    }

    func pageViewController(
        _: UIPageViewController,
        viewControllerAfter viewController: UIViewController
    ) -> UIViewController? {

        guard let index = index(of: viewController), index < tabCount - 1 else { return nil }
        return getViewController(at: index + 1)
    }

    // MARK: - PageView Delegate
    // Syncs index when user swipes
    func pageViewController(
        _: UIPageViewController,
        didFinishAnimating finished: Bool,
        previousViewControllers: [UIViewController],
        transitionCompleted completed: Bool
    ) {

        if completed,
           let current = viewControllers?.first,
           let index = index(of: current) {

            selectedIndex = index
            onIndexChanged?(index)
            onScrollProgressChanged?(0)
        }
    }
}
