# 0003 — Controller ownership

## Status

Accepted for LD-002.

## Decision

Each dock has its own `LiquidDockController`. The widget creates one when `controller` is null and disposes that instance. An external controller is attached and detached, and the application disposes it.

A second `attach` throws. `handleScroll` after disposal is a no-op. Other mutations throw.

There is no static registration.

## Consequences

Several docks can exist in one tree. Sharing one controller between them is an error.
