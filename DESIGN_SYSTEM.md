# CareSync Design System

## Colors

### Primary Colors
```swift
csPrimary       = #4A90A4   // Soft teal - main accent
csSecondary     = #7CB342   // Soft green - secondary actions
```

### Status Colors
```swift
csSuccess       = #66BB6A   // Green - success states
csWarning       = #FFB74D   // Orange - warnings
csDanger        = #EF5350   // Red - errors, emergencies
```

### Text Colors
```swift
csTextPrimary   = Dynamic   // Main text
csTextSecondary = Gray      // Secondary text
csTextTertiary  = Light Gray // Hints, placeholders
```

### Background Colors
```swift
csBackground        = Dynamic system background
csCardBackground    = Dynamic elevated surface
csSurfaceSecondary  = Secondary surface
```

---

## Typography

```swift
csDisplayLarge      // 34pt, Bold - Hero text
csDisplayMedium     // 28pt, Bold - Screen titles
csHeadingLarge      // 22pt, Semibold - Section headers
csHeadingMedium     // 20pt, Semibold - Card headers
csHeadingSmall      // 17pt, Semibold - Item headers
csBodyLarge         // 17pt, Regular - Main body
csBodyMedium        // 15pt, Regular - Body text
csBodySmall         // 13pt, Regular - Secondary text
csCaption           // 12pt, Regular - Captions
csLabel             // 14pt, Medium - Form labels
```

**Design Principle**: Fonts are intentionally large for older caregivers (30-70 years old)

---

## Spacing

```swift
CSSpacing.xs    = 4pt
CSSpacing.sm    = 8pt
CSSpacing.md    = 16pt
CSSpacing.lg    = 24pt
CSSpacing.xl    = 32pt
```

---

## Corner Radius

```swift
CSRadius.small  = 8pt
CSRadius.medium = 12pt
CSRadius.large  = 16pt
CSRadius.full   = 9999pt  // Full circle
```

---

## Components

### CSCard
Standard card container with elevation and padding.

```swift
CSCard {
    // Content
}
```

### CSPrimaryButtonStyle
Main action button - filled with primary color.

```swift
Button("Action") { }
    .buttonStyle(CSPrimaryButtonStyle())
```

### CSSecondaryButtonStyle
Secondary action - outlined style.

### CSSmallButtonStyle
Compact button for inline actions.

### CSTextField
Styled text input with floating label.

```swift
CSTextField(
    title: "Label",
    text: $value,
    placeholder: "Placeholder"
)
```

### CSTextEditor
Multi-line text input.

```swift
CSTextEditor(
    title: "Notes",
    text: $notes,
    placeholder: "Enter notes...",
    minHeight: 100
)
```

### CSStepIndicator
Onboarding progress dots.

```swift
CSStepIndicator(totalSteps: 4, currentStep: 2)
```

### CSEmptyState
Placeholder for empty lists.

```swift
CSEmptyState(
    icon: "calendar",
    title: "No Shifts",
    message: "Add your first shift"
)
```

### CSPainScale
0-10 pain slider with emoji faces.

```swift
CSPainScale(painLevel: $level)
```

### CSMoodPicker
5-level mood selection with emojis.

```swift
CSMoodPicker(selectedMood: $mood)
```

---

## Design Principles

1. **Large Touch Targets** - Minimum 44pt for all interactive elements
2. **High Contrast** - Meets WCAG AA standards
3. **Calming Colors** - Soft blues/greens reduce stress for caregivers
4. **Clear Hierarchy** - Important actions are visually prominent
5. **Minimal Clicks** - Complete tasks in fewest steps possible
6. **Offline First** - Works without internet, syncs when available
7. **Dark Mode** - Full support for overnight caregivers

---

## Accessibility

- Dynamic Type support
- Reduced Motion mode
- High Contrast mode
- VoiceOver labels
