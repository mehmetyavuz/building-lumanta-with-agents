# File ownership plan for the interface redesign

Shortened from the redesign spec. "Planned owner" is the agent and model the plan assigned before the work began.

| Files | Change | Planned owner |
|---|---|---|
| `UI/DesignSystem/*` | New theme, type, motion, buttons, controls, sheets, gallery | Opus A (step 1) |
| `Resources/Localizable.xcstrings` | All new strings, English and Turkish, so no one else touches the file | Opus A (step 1) |
| `App/RootView.swift` | Inject the theme, set transitions | Opus A (step 1) |
| `LumantaTests/LumaThemeTests.swift` | Contrast checks for every world and time of day | Opus A (step 1) |
| `UI/MenuOverlay.swift`, `UI/HUDOverlay.swift` | Rewrite | Opus B (step 2) |
| `UI/RunEndCard.swift`, `UI/PauseSheet.swift`, `UI/ConstellationView.swift` | Rewrite the views, leave the timer and drawing code alone | Opus C (step 2) |
| `UI/SettingsSheet.swift` | Rewrite | Sonnet 1 (step 2) |
| `UI/TidesSheet.swift` | Rewrite | Sonnet 2 (step 2) |
| `UI/AtlasSheet.swift` | Rewrite | Sonnet 3 (step 2) |
| `UI/StoreSheet.swift` | Restyle, leave the purchase code alone | Sonnet 4 (step 2) |

## Steps

1. **Foundation: one agent, blocking.** Build the design system to the agreed API. The old screens must still compile. Done when the component gallery matches the mockup and the tests pass.
2. **Screens: parallel, one file-set each, no shared files.** Each screen uses only the design system API. A missing component is requested from the foundation owner, not rebuilt locally.
3. **Verification: one integrator.** Screenshots of every screen across device sizes, day and night, English and Turkish.
4. **Cleanup.** Remove dead styles, update the docs, run the full test suite.

## Why the plan split it this way

- **Harder work:** contrast guarantees, custom controls with accessibility support, and the screens that sit over the live game with little room.
- **Simpler work:** the four sheets. They sit on a solid background, their logic already existed, and they mostly recombine finished components.
