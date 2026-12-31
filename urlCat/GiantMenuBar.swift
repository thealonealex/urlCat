//  Thanks to Morris (Mcrich23) for writing the GiantMenuBar implementation!

import AppKit
import Combine
import SFGiant
import SwiftUI

// MARK: - SwiftUI

/// A `MenuBarExtra` with an SFGiant icon that supports symbol effects.
///
/// Use it like `MenuBarExtra`, with `icon:` in place of `systemImage:`. Nothing animates by
/// default. Add `contentTransition(_:)` or `symbolEffect(_:)` as you would on an `Image`.
struct GiantMenuBarExtra<Label: View, Content: View>: Scene {
    private let isInserted: Binding<Bool>?
    private let label: Label
    private let content: Content
    private var opensWindow = false
    private var primaryAction: (@MainActor @Sendable () -> Void)?
    private var contentTransition: ContentTransition?
    private var effects: [GiantSymbolEffect] = []

    @State private var controller = GiantMenuBarController()

    init(@ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.init(optionallyInserted: nil, content: content, label: label)
    }

    init(isInserted: Binding<Bool>, @ViewBuilder content: () -> Content, @ViewBuilder label: () -> Label) {
        self.init(optionallyInserted: isInserted, content: content, label: label)
    }

    private init(optionallyInserted isInserted: Binding<Bool>?, content: () -> Content, label: () -> Label) {
        self.isInserted = isInserted
        self.content = content()
        self.label = label()
    }

    var body: some Scene {
        // Reading the binding here makes this scene update when it changes.
        let _ = isInserted?.wrappedValue
        let _ = controller.setNeedsUpdate(configuration)
        // A Scene must contain another scene; this one is never inserted.
        MenuBarExtra("", isInserted: .constant(false)) { EmptyView() }
    }

    private var configuration: GiantMenuBarConfiguration {
        var configuration = GiantMenuBarConfiguration(label: AnyView(label), content: AnyView(content))
        configuration.isInserted = isInserted
        configuration.opensWindow = opensWindow
        configuration.primaryAction = primaryAction
        configuration.contentTransition = contentTransition
        configuration.effects = effects
        return configuration
    }

    /// Sets the style, like the scene modifier of the same name.
    ///
    /// Apply this before any other scene modifier. Later ones return a plain scene.
    func menuBarExtraStyle<S: MenuBarExtraStyle>(_ style: S) -> Self {
        var copy = self
        copy.opensWindow = style is WindowMenuBarExtraStyle
        return copy
    }

    /// Runs `action` on left-click, and moves the content to right-click.
    func onPrimaryClick(perform action: @escaping @MainActor @Sendable () -> Void) -> Self {
        var copy = self
        copy.primaryAction = action
        return copy
    }

    /// Sets how the icon changes from one symbol to another, such as
    /// `.symbolEffect(.replace.magic(fallback: .downUp))`.
    ///
    /// As with any content transition, the label must stay the same view. Switch symbols
    /// with a ternary, not `if` and `else`.
    func contentTransition(_ transition: ContentTransition) -> Self {
        var copy = self
        copy.contentTransition = transition
        return copy
    }

    /// Runs a symbol effect while `isActive` is true.
    func symbolEffect(
        _ effect: some IndefiniteSymbolEffect & SymbolEffect,
        options: SymbolEffectOptions = .default,
        isActive: Bool = true
    ) -> Self {
        var copy = self
        copy.effects.append(GiantSymbolEffect { AnyView($0.symbolEffect(effect, options: options, isActive: isActive)) })
        return copy
    }

    /// Runs a symbol effect each time `value` changes.
    func symbolEffect(
        _ effect: some DiscreteSymbolEffect & SymbolEffect,
        options: SymbolEffectOptions = .default,
        value: some Equatable
    ) -> Self {
        var copy = self
        copy.effects.append(GiantSymbolEffect { AnyView($0.symbolEffect(effect, options: options, value: value)) })
        return copy
    }
}

// MARK: - Title initializers

extension GiantMenuBarExtra where Label == SwiftUI.Label<Text, SFGiant> {
    init<Symbol: SFSymbolExpression>(_ titleKey: LocalizedStringKey, icon symbol: Symbol, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label { Text(titleKey) } icon: { SFGiant(symbol) } }
    }

    @_disfavoredOverload init<Symbol: SFSymbolExpression>(_ titleResource: LocalizedStringResource, icon symbol: Symbol, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label { Text(titleResource) } icon: { SFGiant(symbol) } }
    }

    @_disfavoredOverload init<S: StringProtocol, Symbol: SFSymbolExpression>(_ title: S, icon symbol: Symbol, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label { Text(title) } icon: { SFGiant(symbol) } }
    }

    init<Symbol: SFSymbolExpression>(_ titleKey: LocalizedStringKey, icon symbol: Symbol, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.init(isInserted: isInserted, content: content) { SwiftUI.Label { Text(titleKey) } icon: { SFGiant(symbol) } }
    }

    @_disfavoredOverload init<Symbol: SFSymbolExpression>(_ titleResource: LocalizedStringResource, icon symbol: Symbol, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.init(isInserted: isInserted, content: content) { SwiftUI.Label { Text(titleResource) } icon: { SFGiant(symbol) } }
    }

    @_disfavoredOverload init<S: StringProtocol, Symbol: SFSymbolExpression>(_ title: S, icon symbol: Symbol, isInserted: Binding<Bool>, @ViewBuilder content: () -> Content) {
        self.init(isInserted: isInserted, content: content) { SwiftUI.Label { Text(title) } icon: { SFGiant(symbol) } }
    }
}

// MARK: - AppKit

/// A menu bar item with an SFGiant icon that supports symbol effects.
///
/// Use this directly in AppKit apps. In SwiftUI, use `GiantMenuBarExtra`, which is built on it.
///
/// Left-click runs the first of `onClick`, `popover` and `menu` that's set. Right-click and
/// Control-click open `menu`, or `popover` if there's no menu.
///
/// Keep a strong reference to the item, or it disappears from the menu bar.
@MainActor
final class GiantStatusItem: NSObject {
    var onClick: (() -> Void)? {
        didSet { updateMenuAssignment() }
    }
    var popover: NSPopover? {
        didSet { updateMenuAssignment() }
    }
    var menu: NSMenu? {
        didSet { updateMenuAssignment() }
    }
    /// What VoiceOver reads for the item. It isn't shown in the menu bar.
    var title: String? {
        didSet { statusItem.button?.setAccessibilityLabel(title) }
    }
    /// Whether the item is in the menu bar.
    var isInserted: Bool {
        get { statusItem.isVisible }
        set { if statusItem.isVisible != newValue { statusItem.isVisible = newValue } }
    }
    /// Runs when someone drags the item out of the menu bar. When nil, it can't be removed.
    var onRemove: (() -> Void)? {
        didSet { statusItem.behavior = onRemove == nil ? [] : .removalAllowed }
    }

    fileprivate var effects: [GiantSymbolEffect] = []

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let renderer = GiantIconRenderer()
    private var label = AnyView(EmptyView())
    private var visibility: NSKeyValueObservation?

    /// Creates an item that shows `icon`.
    ///
    /// - Parameter title: What VoiceOver reads for the item.
    convenience init(_ title: String, icon: some SFSymbolExpression) {
        self.init { SFGiant(icon) }
        // Setting the title here directly would skip its `didSet`.
        setIcon(icon, title: title)
    }

    /// Creates an item that shows a SwiftUI view.
    init(@ViewBuilder label: () -> some View) {
        super.init()
        statusItem.button?.target = self
        statusItem.button?.action = #selector(handleClick)
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        statusItem.button?.imagePosition = .imageOnly
        renderer.onFrame = { [weak self] in self?.show($0) }
        setLabel(label)

        visibility = statusItem.observe(\.isVisible, options: [.old, .new]) { [weak self] _, change in
            guard change.oldValue == true, change.newValue == false else { return }
            DispatchQueue.main.async { MainActor.assumeIsolated { self?.onRemove?() } }
        }
    }

    // MARK: Icon

    /// Shows a new icon instantly. Leave out `title` to keep the current one.
    func setIcon(_ icon: some SFSymbolExpression, title: String? = nil) {
        if let title { self.title = title }
        update(AnyView(SFGiant(icon)), contentTransition: nil)
    }

    /// Shows a new icon with a symbol transition, like `NSImageView.setSymbolImage`.
    func setIcon(
        _ icon: some SFSymbolExpression,
        title: String? = nil,
        contentTransition: some ContentTransitionSymbolEffect & SymbolEffect,
        options: SymbolEffectOptions = .default
    ) {
        if let title { self.title = title }
        update(AnyView(SFGiant(icon)), contentTransition: .symbolEffect(contentTransition, options: options))
    }

    /// Shows a new SwiftUI view, and takes the title from its text.
    func setLabel(contentTransition: ContentTransition? = nil, @ViewBuilder _ label: () -> some View) {
        let label = label()
        title = label.menuTitle
        update(AnyView(label), contentTransition: contentTransition)
    }

    private func update(_ label: AnyView, contentTransition: ContentTransition?) {
        self.label = label
        renderer.update(label, contentTransition: contentTransition, effects: effects)
    }

    private func show(_ image: NSImage) {
        statusItem.button?.image = image
        if statusItem.length != image.size.width {
            statusItem.length = image.size.width
        }
    }

    // MARK: Symbol effects

    /// Adds an effect that plays once each time you add it.
    func addSymbolEffect(_ effect: some DiscreteSymbolEffect & SymbolEffect, options: SymbolEffectOptions = .default) {
        play(effect, options: options)
    }

    /// Adds an effect that lasts until you remove it.
    func addSymbolEffect(_ effect: some IndefiniteSymbolEffect & SymbolEffect, options: SymbolEffectOptions = .default) {
        hold(effect, options: options)
    }

    /// Adds an effect that plays once, unless `options` repeats it.
    ///
    /// `pulse` repeats by default, as it does in `NSImageView`.
    func addSymbolEffect(
        _ effect: some DiscreteSymbolEffect & IndefiniteSymbolEffect & SymbolEffect,
        options: SymbolEffectOptions = .default
    ) {
        if effect is PulseSymbolEffect, options == .default {
            hold(effect, options: options)
        } else {
            play(effect, options: options)
        }
    }

    /// Stops every effect of the same type as `effect`.
    func removeSymbolEffect(ofType effect: some SymbolEffect) {
        effects.removeAll { $0.type == ObjectIdentifier(type(of: effect)) }
        update(label, contentTransition: nil)
    }

    func removeAllSymbolEffects() {
        effects.removeAll()
        update(label, contentTransition: nil)
    }

    private func hold<Effect: IndefiniteSymbolEffect & SymbolEffect>(_ effect: Effect, options: SymbolEffectOptions) {
        replaceEffect(ofType: Effect.self) { AnyView($0.symbolEffect(effect, options: options, isActive: true)) }
    }

    private func play<Effect: DiscreteSymbolEffect & SymbolEffect>(_ effect: Effect, options: SymbolEffectOptions) {
        // SwiftUI plays the effect when its value changes, so show the old value first.
        for isPlaying in [false, true] {
            replaceEffect(ofType: Effect.self) { AnyView($0.symbolEffect(effect, options: options, value: isPlaying)) }
        }
    }

    private func replaceEffect(ofType type: Any.Type, with apply: @escaping (AnyView) -> AnyView) {
        let new = GiantSymbolEffect(type: ObjectIdentifier(type), apply: apply)
        if let index = effects.firstIndex(where: { $0.type == new.type }) {
            effects[index] = new
        } else {
            effects.append(new)
        }
        update(label, contentTransition: nil)
    }

    // MARK: Clicks

    /// With only a menu to open, AppKit handles it natively, on mouse-down.
    private func updateMenuAssignment() {
        statusItem.menu = onClick == nil && popover == nil ? menu : nil
    }

    @objc private func handleClick() {
        let event = NSApp.currentEvent
        let isSecondary = event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true
        if isSecondary, menu != nil {
            openMenu()
        } else if let onClick, !isSecondary || popover == nil {
            onClick()
        } else {
            togglePopover()
        }
    }

    private func openMenu() {
        // Assigning the menu only while it's open keeps left-click free for the action.
        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        updateMenuAssignment()
    }

    private func togglePopover() {
        guard let popover, let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            NSApp.activate()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}

// MARK: - SwiftUI to AppKit bridge

private struct GiantMenuBarConfiguration {
    var label: AnyView
    var content: AnyView
    var isInserted: Binding<Bool>?
    var opensWindow = false
    var primaryAction: (@MainActor @Sendable () -> Void)?
    var contentTransition: ContentTransition?
    var effects: [GiantSymbolEffect] = []
}

@MainActor @Observable
private final class GiantContentStore {
    var content = AnyView(EmptyView())
}

/// Keeps a menu or popover's root view fixed while its content changes.
///
/// Replacing `NSHostingMenu.rootView` directly can crash in SwiftUI.
private struct GiantHostedContent: View {
    let store: GiantContentStore
    var body: some View { store.content }
}

/// Passes changes from the SwiftUI scene to its `GiantStatusItem`.
@MainActor
private final class GiantMenuBarController {
    private var item: GiantStatusItem?
    private let store = GiantContentStore()
    private lazy var menu = NSHostingMenu(rootView: GiantHostedContent(store: store))
    private lazy var popover = makePopover()

    /// Applies the new values after the current SwiftUI update finishes.
    func setNeedsUpdate(_ configuration: GiantMenuBarConfiguration) {
        DispatchQueue.main.async { self.update(configuration) }
    }

    private func update(_ configuration: GiantMenuBarConfiguration) {
        store.content = configuration.content
        let isInserted = configuration.isInserted?.wrappedValue ?? true
        // Nothing appears until the item is first inserted.
        guard isInserted || item != nil else { return }

        let item: GiantStatusItem
        if let existing = self.item {
            item = existing
            item.effects = configuration.effects
            item.setLabel(contentTransition: configuration.contentTransition) { configuration.label }
        } else {
            item = GiantStatusItem { configuration.label }
            item.effects = configuration.effects
            item.setLabel { configuration.label }
            self.item = item
        }
        item.isInserted = isInserted
        if let binding = configuration.isInserted {
            item.onRemove = { binding.wrappedValue = false }
        } else {
            item.onRemove = nil
        }

        item.menu = configuration.opensWindow ? nil : menu
        item.popover = configuration.opensWindow ? popover : nil
        item.onClick = configuration.primaryAction
    }

    private func makePopover() -> NSPopover {
        let host = NSHostingController(rootView: GiantHostedContent(store: store))
        host.sizingOptions = .preferredContentSize
        let popover = NSPopover()
        popover.behavior = .transient
        popover.contentViewController = host
        return popover
    }
}

// MARK: - Rendering

private struct GiantSymbolEffect {
    var type: ObjectIdentifier?
    var apply: (AnyView) -> AnyView
}

@MainActor @Observable
private final class GiantIconStore {
    var icon = AnyView(EmptyView())
}

private struct GiantIconCanvas: View {
    let store: GiantIconStore

    var body: some View {
        store.icon.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Plays an icon's animations off screen and delivers each frame as a finished template image.
///
/// SwiftUI draws the parts of an animating symbol in separate views, and the menu bar can show
/// those parts out of place for a frame. Whole images on the button can't come apart.
@MainActor
private final class GiantIconRenderer {
    var onFrame: ((NSImage) -> Void)?

    private let store = GiantIconStore()
    private let host: NSHostingView<GiantIconCanvas>
    private let window: NSWindow
    private let scale = max(2, NSScreen.screens.map(\.backingScaleFactor).max() ?? 2)
    private var lastFrame: NSBitmapImageRep?
    private var timer: Timer?
    private var lastChange: TimeInterval = 0
    private var startTime: TimeInterval = 0
    private var skipsNextFrame = false

    /// Reports when an observable model changes the label. It never draws the icon itself.
    private let labelObserver = ImageRenderer(content: AnyView(EmptyView()))
    private var labelChanges: AnyCancellable?

    /// How long an icon must stay still before capturing stops. Repeating effects can pause.
    private static let idleLimit: TimeInterval = 2
    /// How long an icon animates at 60 frames per second before dropping to 30 to save power.
    private static let fullRateLimit: TimeInterval = 3

    init() {
        host = NSHostingView(rootView: GiantIconCanvas(store: store))
        host.sizingOptions = []
        window = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.contentView = host
        labelChanges = labelObserver.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                MainActor.assumeIsolated {
                    // Reading the image makes the observer report the next change too.
                    _ = self?.labelObserver.cgImage
                    self?.startCapturing()
                }
            }
    }

    func update(_ label: AnyView, contentTransition: ContentTransition?, effects: [GiantSymbolEffect]) {
        let icon = label
            .labelStyle(.iconOnly)
            .font(.system(size: 15))
            .foregroundStyle(.black)
            .fixedSize()
        resize(toFit: NSHostingView(rootView: icon).fittingSize.width)

        let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        let animated = effects.reduce(AnyView(icon.contentTransition(contentTransition ?? .identity))) { $1.apply($0) }
        withAnimation(contentTransition == nil || reduceMotion ? nil : .default) {
            store.icon = AnyView(animated.symbolEffectsRemoved(reduceMotion))
        }
        labelObserver.content = label
        _ = labelObserver.cgImage
        capture()
        startCapturing()
    }

    private func resize(toFit iconWidth: CGFloat) {
        let height = NSStatusBar.system.thickness
        let width = max(height, ((iconWidth + 6) / 2).rounded(.up) * 2)
        // Ignoring small differences keeps neighboring items still during a transition.
        guard abs(width - host.frame.width) > 2 else { return }
        window.setContentSize(NSSize(width: width, height: height))
    }

    // MARK: Capturing

    private func startCapturing() {
        lastChange = ProcessInfo.processInfo.systemUptime
        startTime = lastChange
        guard timer == nil else { return }
        let timer = Timer(timeInterval: 1 / 60, repeats: true) { [weak self] timer in
            guard let self else { return timer.invalidate() }
            MainActor.assumeIsolated { self.tick() }
        }
        // Common modes keep the animation running while a menu is open or the mouse is down.
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        skipsNextFrame = now - startTime > Self.fullRateLimit && !skipsNextFrame
        if skipsNextFrame { return }
        capture()
        if now - lastChange > Self.idleLimit {
            timer?.invalidate()
            timer = nil
        }
    }

    private func capture() {
        host.layoutSubtreeIfNeeded()
        let size = host.bounds.size
        guard let frame = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ) else { return }
        frame.size = size
        host.cacheDisplay(in: host.bounds, to: frame)
        guard !frame.hasSamePixels(as: lastFrame) else { return }

        lastFrame = frame
        lastChange = ProcessInfo.processInfo.systemUptime
        let image = NSImage(size: size)
        image.addRepresentation(frame)
        image.isTemplate = true
        onFrame?(image)
    }
}

private extension NSBitmapImageRep {
    func hasSamePixels(as other: NSBitmapImageRep?) -> Bool {
        guard let other, pixelsWide == other.pixelsWide, bytesPerPlane == other.bytesPerPlane,
              let data = bitmapData, let otherData = other.bitmapData
        else { return false }
        return memcmp(data, otherData, bytesPerPlane) == 0
    }
}

private extension View {
    /// The label's text, or its symbol's description if it has no text.
    ///
    /// SwiftUI has no direct way to read a view's text, but it converts a menu item's label to a title.
    @MainActor var menuTitle: String? {
        let menu = NSHostingMenu(rootView: Button {} label: { self })
        menu.update()
        guard let item = menu.items.first else { return nil }
        return item.title.isEmpty ? item.image?.accessibilityDescription : item.title
    }
}
