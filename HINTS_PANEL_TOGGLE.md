# Hints Panel Toggle Feature

## Overview
Added functionality to hide/show the hints panel during the Discussion phase, and automatically hide it during Voting to improve player visibility and selection.

## Changes Made

### 1. Added State Variable
- **File:** `lib/screens/enhanced_game_screen.dart`
- **Change:** Added `bool _showHintsPanel = true;` to track hints panel visibility

### 2. Auto-Hide During Voting
- **When:** Voting phase starts
- **Behavior:** The hints panel is automatically hidden to ensure players are clearly visible and selectable
- **Implementation:** Set `_showHintsPanel = false` in `_startVotingPhase()`

### 3. Auto-Show During Discussion
- **When:** Discussion phase starts
- **Behavior:** The hints panel is automatically shown so players can review hints
- **Implementation:** Set `_showHintsPanel = true` in `_startDiscussionPhase()`

### 4. Manual Toggle Button
- **Location:** Discussion phase actions panel
- **Appearance:** A toggle button with eye icon (visibility/visibility_off)
- **Functionality:** 
  - Shows "Hide Hints" when panel is visible
  - Shows "Show Hints" when panel is hidden
  - Includes haptic feedback on toggle
  - Positioned on the right side of the action area

## User Experience Flow

1. **Hint Submission Phase** → Hints panel starts visible (default)
2. **Discussion Phase** → Hints panel is visible by default with toggle button
   - User can click "Hide Hints" to hide the panel
   - User can click "Show Hints" to show it again
3. **Voting Phase** → Hints panel automatically hides to show all players clearly
4. **Next Round** → Process repeats

## Benefits

1. **Better Voting Experience:** Players are clearly visible and selectable without the hints panel blocking the view
2. **Flexible Discussion:** Users can toggle hints on/off based on their preference
3. **Automatic Management:** The game automatically manages panel visibility at phase transitions
4. **Smooth UX:** Includes haptic feedback and clear visual indicators

## Technical Details

- The hints panel only appears when `_playerHints.isNotEmpty && _showHintsPanel`
- The toggle button only appears when `_playerHints.isNotEmpty`
- Uses Flutter's `TextButton.icon` for the toggle control
- Icon changes between `Icons.visibility_off` (when shown) and `Icons.visibility` (when hidden)

