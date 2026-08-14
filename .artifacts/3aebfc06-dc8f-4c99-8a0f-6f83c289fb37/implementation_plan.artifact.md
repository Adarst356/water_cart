# Implementation Plan: Comprehensive Accessibility & Overflow Audit

## Goal
Fix remaining `RenderFlex` overflows, text clipping, and UI warnings that occur when system fonts or display sizes are maximized. Ensure every component adapts intelligently to large text scaling.

## User Review Required

> [!IMPORTANT]
> I will be making structural changes to rows that contain labels and values. In extreme text scaling scenarios, these will now wrap to multiple lines (stacked vertically) instead of staying on one line and overflowing.

## Proposed Changes

### 1. Fix ListTile Assertions
- **[MODIFY] [profile_screen.dart](file:///D:/Adarsh/water_cart/lib/modules/dashboard/profile/profile_screen.dart)**
    - Wrap `ListTile` children in `Material` widgets to ensure ink splashes are correctly rendered when inside decorated containers.

### 2. Fix Dashboard & Home Overflows
- **[MODIFY] [home_screen.dart](file:///D:/Adarsh/water_cart/lib/modules/dashboard/home/home_screen.dart)**
    - Audit line 452 (and surrounding). Use `Expanded` or `Flexible` for text elements in info rows.
    - Use `Wrap` for "badges" or "info chips" that might exceed screen width.

### 3. Fix Subscription Screen Overflows (As seen in screenshot)
- **[MODIFY] [subscriptions_screen.dart](file:///D:/Adarsh/water_cart/lib/modules/dashboard/subscription/subscriptions_screen.dart)**
    - **"You Save" Banner**: Use `Flexible` for the text to allow multi-line wrapping.
    - **Billing Rows**: Ensure labels and values are wrapped in `Expanded`/`Flexible` to handle long strings and large fonts.
    - **Plan Cards**: Ensure the "Save Label" and price don't push each other off-screen.

### 4. Global Row Strategy
- I will replace standard `Row` + `Text` combinations in detail-heavy areas with a pattern that uses `Flexible` text or `Wrap` to ensure content stays within bounds.

## Verification Plan

### Manual Verification
- **Font Scale 2.0x**: Verify all audited screens (Home, Profile, Subscriptions, Details) with maximum font scaling.
- **Small Screen Test**: Test on a 4-inch device emulator to catch horizontal overflows.
- **Orientation**: Verify that wrapping logic works correctly in both Portrait and Landscape.
