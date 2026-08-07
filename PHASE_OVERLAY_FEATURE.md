# Phase Transition Overlay Feature

## Overview
Added animated overlay messages that appear in the center of the screen when transitioning to Discussion or Voting phases, then automatically fade away after 2 seconds.

## Changes Made

### 1. State Variables Added
- **File:** `lib/screens/enhanced_game_screen.dart`
- **New Variables:**
  - `bool _showPhaseOverlay = false;` - Controls overlay visibility
  - `String _phaseOverlayText = '';` - Text to display in overlay
  - `IconData _phaseOverlayIcon = Icons.info;` - Icon to display in overlay

### 2. Phase Overlay Method
- **Method:** `_showPhaseTransitionOverlay(String text, IconData icon, Color color)`
- **Behavior:** 
  - Sets the overlay state to visible with the provided text and icon
  - Automatically hides the overlay after 2 seconds using a delayed future
  - Includes safety check with `mounted` to prevent errors

### 3. Discussion Phase Overlay
- **When:** Discussion phase starts via `_startDiscussionPhase()`
- **Display:** 
  - Text: "💬 DISCUSSION PHASE\nShare your suspicions"
  - Icon: `Icons.forum_rounded`
  - Color: Blue gradient (blue → cyan)
- **Duration:** Visible for 2 seconds, then fades out

### 4. Voting Phase Overlay
- **When:** Voting phase starts via `_startVotingPhase()`
- **Display:**
  - Text: "🗳️ VOTING PHASE\nChoose the imposter wisely"
  - Icon: `Icons.how_to_vote_rounded`
  - Color: Orange gradient (orange → deep orange)
- **Duration:** Visible for 2 seconds, then fades out

### 5. UI Implementation
- **Layout:** Added `Stack` widget in main build method to layer overlay on top of game content
- **Widget:** `_buildPhaseOverlay(ThemeData theme)` method creates the overlay UI
- **Animation:** 
  - `AnimatedOpacity` for fade in/out effect (500ms duration)
  - `TweenAnimationBuilder` for scale animation (starts at 0.5, scales to 1.0)
  - Semi-transparent black background (70% opacity) to dim the game area

### 6. Visual Design
- **Container:**
  - Gradient background (changes based on phase)
  - Rounded corners (24px radius)
  - White border with 30% opacity
  - Glowing shadow effect matching phase color
  - Padding: 48px horizontal, 32px vertical
- **Content:**
  - Large icon (64px) at the top
  - Phase text below in bold, centered
  - Font size: 28px

## User Experience Flow

1. **Discussion Phase Begins:**
   - Screen dims with semi-transparent overlay
   - Blue gradient box appears in center with scale animation
   - Shows discussion icon and text
   - Fades away after 2 seconds
   - Game continues normally

2. **Voting Phase Begins:**
   - Screen dims with semi-transparent overlay
   - Orange gradient box appears in center with scale animation
   - Shows voting icon and text
   - Fades away after 2 seconds
   - Players can vote once overlay disappears

## Benefits

1. **Clear Phase Indication:** Players immediately know when a new phase has started
2. **Visual Hierarchy:** The overlay draws attention to important phase transitions
3. **Non-Intrusive:** Automatically fades away so it doesn't block gameplay
4. **Smooth Animations:** Scale and fade effects create a polished, professional feel
5. **Thematic Colors:** Different colors for different phases help with visual recognition
6. **Accessibility:** Large text and icons make it easy to read at a glance

## Technical Details

- The overlay uses a `Stack` widget to position itself on top of the main game content
- `AnimatedOpacity` provides smooth fade-in and fade-out transitions
- `TweenAnimationBuilder` creates a scale-up effect when the overlay appears
- The overlay is conditionally rendered: `if (_showPhaseOverlay) _buildPhaseOverlay(theme)`
- Timer uses `Future.delayed` with a `mounted` check to safely hide the overlay
- Phase-specific colors and icons are dynamically applied based on the current game phase

