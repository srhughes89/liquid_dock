# 0002 — Selection state

## Status

Accepted for LD-002.

## Decision

A destination index and a trailing selection are different fields. Search is not a controller concept. An application that wants Search as a tab puts it in `items`.

Expanded trailing content hides the cluster. `LiquidDockTrailingLayout.compactWhenSelected` compacts the cluster when the trailing slot is selected and not expanded. `unchanged` leaves the cluster expanded in that case.

## Consequences

Applications can return to the previous destination with `clearTrailing` without storing an out-of-range index.
