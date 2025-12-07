# SwiftUI Performance Patterns

A practical guide for building fast, responsive SwiftUI apps. Written for developers coming from UIKit/Storyboards who understand iOS fundamentals but want to avoid SwiftUI's hidden performance traps.

---

## The Core Problem: SwiftUI's Render Cycle

SwiftUI re-evaluates your `body` property whenever state changes. This is powerful but dangerous:

```swift
// BAD: Every DiceView rebuilds when ANY property changes
class DiceManager: ObservableObject {
    @Published var allSets: [DiceSet] = []        // Change here...
    @Published var activeSets: [DiceType: DiceSet] = [:]
    @Published var showRollResult: Bool = false   // ...triggers rebuild HERE too
}
```

When you use `@ObservedObject var diceManager: DiceManager`, your view subscribes to ALL `@Published` properties. One change = all observers rebuild.

---

## Pattern 1: Granular State (Most Important)

**Problem**: Monolithic ObservableObject causes cascade rebuilds.

**Solution**: Split state by concern, or pass only what views need.

```swift
// BEFORE: One big manager
struct DiceView: View {
    @ObservedObject var diceManager: DiceManager  // Observes everything
}

// AFTER: Pass only what's needed
struct DiceView: View {
    let diceType: DiceType
    let activeSet: DiceSet?                       // Just the data
    let onRoll: () -> Void                        // Just the action
    let onTap: () -> Void
}
```

**Why this works**: The view only rebuilds when `activeSet` actually changes for THIS die, not when unrelated state updates.

**Alternative - Nested ObservableObject per concern**:
```swift
class DiceManager: ObservableObject {
    @Published var rollState = RollState()       // Separate observable
    @Published var setManager = SetManager()     // Separate observable
}

// Views subscribe to only what they need
struct RollResultView: View {
    @ObservedObject var rollState: RollState     // Only roll changes trigger rebuild
}
```

---

## Pattern 2: Extract Heavy Computed Views

**Problem**: Complex views in computed properties recalculate every render.

```swift
// BAD: LinearGradient + shadow recalculated on every body call
private var dieFace: some View {
    ZStack {
        RoundedRectangle(cornerRadius: 12)
            .fill(LinearGradient(...))           // Created fresh each time
            .shadow(...)                          // Recalculated each time
    }
}
```

**Solution**: Extract to a separate struct with Equatable.

```swift
// GOOD: Separate struct, SwiftUI can diff and skip if unchanged
struct DieFaceView: View, Equatable {
    let iconName: String

    static func == (lhs: DieFaceView, rhs: DieFaceView) -> Bool {
        lhs.iconName == rhs.iconName
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(LinearGradient(...))
                .shadow(...)
            Image(systemName: iconName)
        }
    }
}

// Usage with .equatable() modifier
DieFaceView(iconName: diceType.iconName)
    .equatable()
```

**Why this works**: SwiftUI calls `==` before re-rendering. If equal, it skips the body entirely.

---

## Pattern 3: Cache Expensive Objects

**Problem**: Creating objects on every interaction.

```swift
// BAD: New generator every roll
func roll() {
    let feedback = UIImpactFeedbackGenerator(style: .medium)  // Allocation
    feedback.impactOccurred()
}
```

**Solution**: Cache at the appropriate scope.

```swift
// GOOD: Single instance, prepared for use
class DiceManager: ObservableObject {
    private let haptic = UIImpactFeedbackGenerator(style: .medium)

    init() {
        haptic.prepare()  // Pre-warm the haptic engine
    }

    func roll() {
        haptic.impactOccurred()
        haptic.prepare()  // Prepare for next use
    }
}
```

---

## Pattern 4: Static Content as Constants

**Problem**: Gradients/colors recreated every render.

```swift
// BAD: Created in body
.fill(LinearGradient(
    colors: [Color.metal, Color.metal.opacity(0.7)],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
))
```

**Solution**: Define as static constants.

```swift
// GOOD: Created once at app launch
extension LinearGradient {
    static let metalSheen = LinearGradient(
        colors: [.metal, .metal.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// Usage
.fill(.metalSheen)
```

---

## Pattern 5: Lazy Background Shapes

**Problem**: Background geometry drawn even when covered/unchanged.

**Solution**: Use `drawingGroup()` for complex composites.

```swift
// Complex background with multiple layers
GeometricBackground()
    .drawingGroup()  // Renders to Metal texture, composited as single layer
```

**When to use**:
- Multiple overlapping shapes
- Blur effects
- Complex gradients
- Anything with >5 layers

**When NOT to use**:
- Simple single-color backgrounds
- Content that changes frequently (defeats caching purpose)

---

## Pattern 6: Conditional View Presence

**Problem**: Views in hierarchy even when hidden consume resources.

```swift
// SUBOPTIMAL: RollResultView always exists, just invisible
if showResult {
    RollResultView()
}
```

**Better**: Use `@ViewBuilder` with explicit nil.

```swift
// GOOD: View truly absent when not needed
@ViewBuilder
private var rollResultOverlay: some View {
    if diceManager.showRollResult, let roll = diceManager.currentRoll {
        RollResultView(roll: roll, onDismiss: diceManager.dismissRollResult)
            .transition(.scale.combined(with: .opacity))
    }
}
```

This is mostly fine in SwiftUI - the `if` statement already removes the view. Just avoid keeping state in the conditional view that you expect to persist.

---

## Pattern 7: Prefer `let` Over Computed Access

**Problem**: Dictionary/array access in body triggers observation.

```swift
// TRIGGERS FULL OBSERVATION
if let activeSet = diceManager.activeSets[diceType] {
    Text(activeSet.name)
}
```

**Solution**: Pass data as `let` constants from parent.

```swift
// Parent extracts once
ForEach(DiceType.allCases) { type in
    DiceView(
        diceType: type,
        activeSet: diceManager.activeSets[type]  // Extracted here
    )
}

// Child receives as let - no observation
struct DiceView: View {
    let diceType: DiceType
    let activeSet: DiceSet?  // Just data, no observation
}
```

---

## Quick Checklist

Before shipping, verify:

- [ ] Views only observe state they actually use
- [ ] Heavy computed properties extracted to Equatable structs
- [ ] Haptic generators cached and prepared
- [ ] Gradients/colors defined as static constants
- [ ] No dictionary access inside observed view bodies
- [ ] Complex backgrounds use `drawingGroup()` when appropriate

---

## Debug Tools

**1. Identify rebuilds**:
```swift
var body: some View {
    let _ = print("DiceView body called: \(diceType)")  // See console spam
    // ...
}
```

**2. Xcode Instruments > SwiftUI**:
- View Body invocations
- Time spent in body
- State change frequency

**3. Add `_printChanges()` (iOS 15+)**:
```swift
var body: some View {
    let _ = Self._printChanges()  // Logs what triggered rebuild
    // ...
}
```

---

## TCA Note

If you're using The Composable Architecture (TCA), these patterns translate directly:

| Vanilla SwiftUI | TCA Equivalent |
|-----------------|----------------|
| Granular @Published | Scoped stores with `scope()` |
| Equatable views | `WithViewStore` with `observe:` closure |
| Passing `let` data | Deriving state in `observe:` |

TCA's `ViewStore` already optimizes observation - but you still need to scope properly to avoid over-observation.

---

## Project-Specific Fixes Applied

1. **DiceView**: Now receives `activeSet` as `let`, actions as closures
2. **DiceManager**: Cached haptic generator with `prepare()`
3. **Gradients**: Extracted to `LinearGradient.metalSheen` constant
4. **DieFaceView**: Extracted with Equatable conformance
5. **GeometricBackground**: Added with `drawingGroup()` for efficiency
