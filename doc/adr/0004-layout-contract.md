# 0004 — Layout contract

## Status

Accepted for LD-002.

## Decision

`LiquidDockMetrics.resolve` is the only height formula. The widget uses it for its own extent and reports the same object.

Scroll collapse and trailing presentation are separate inputs. Disabling minimization clears scroll collapse and ignores later scroll. It does not cancel `collapse()`.

The package does not add the keyboard inset to the dock height. The scaffold, or the application when it positions the dock manually, handles the keyboard.

Large text scales the label. Above 1.3×, the expanded label block reserves two lines. The touch target grows from 48 to at most 64. Compact presentation hides the visual label and keeps the semantic label.

## Consequences

Preferred height and rendered height come from the same function. A fixed reserved height in an application can still disagree if that application does not use `onMetrics`.
