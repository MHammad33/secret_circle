# How to Test Secret Circle Game

## Quick Start

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Navigate through the app:**
   - From home screen → Create/Join Lobby
   - Wait for simulated players to join (or click "Add Players")
   - Click "All Ready" to make all players ready
   - Click "Start Game"

3. **Word Submission:**
   - Enter a word (e.g., "Ocean", "Mountain", "Galaxy")
   - Watch as AI players submit their words automatically
   - Screen auto-advances when all players submitted

4. **Game Rounds:**
   - **Word Reveal:** You'll see either your word OR "IMPOSTER" status
   - **Mystery Phase (30s):** Observe and think
   - **Discussion Phase (90s):** Discuss suspicions (simulated)
   - **Voting Phase (60s):** Select a player and cast your vote
   - **Reveal Phase (30s):** See if the imposter was caught

5. **Game Outcomes:**
   - **Players Win:** If imposter is correctly voted out
   - **Imposter Wins:** If imposter survives all 5 rounds

---

## Test Scenarios

### Scenario 1: Quick Game Test
- Start game with minimum players (5)
- Submit a simple word like "Cat"
- Vote randomly each round
- See if game completes 5 rounds or ends early

### Scenario 2: Imposter Win
- Don't vote for the imposter
- Let all 5 rounds complete
- Verify "Imposter Wins" message appears

### Scenario 3: Players Win
- Pay attention to who the imposter is (check event log)
- Vote for the imposter
- Verify "Victory!" message appears

### Scenario 4: UI Testing
- Test on different screen sizes
- Check all animations work smoothly
- Verify all buttons are responsive
- Check event log updates correctly

---

## Debug Tips

### See Who the Imposter Is
Check the event log at bottom of game screen - it shows all game events including when players are eliminated.

### Speed Up Testing
The game has these timers:
- Mystery: 30s
- Discussion: 90s
- Voting: 60s
- Reveal: 30s

You can skip phases by clicking the "Got it!" button on word reveal dialog, or waiting for the timer to expire.

### Check Vote Results
After voting phase, the event log will show:
- "✅ [Player] was the imposter!" (Players win)
- "❌ [Player] was NOT the imposter!" (Game continues)
- "😈 The imposter survived all rounds!" (Imposter wins)

---

## Known Test Environment Features

- **AI Players:** Automatically join, submit words, and vote
- **Vote Simulation:** AI players have a 40% bias toward voting for the imposter
- **Auto-progression:** Game automatically moves through phases
- **Event Log:** Shows all game actions in real-time

---

## Verify These Features Work

- [ ] Word submission accepts valid words
- [ ] Word submission rejects invalid words (empty, too short, with spaces)
- [ ] Each round shows different word reveal
- [ ] Voting correctly records player's choice
- [ ] Game ends when imposter is caught
- [ ] Game ends after 5 rounds if imposter not caught
- [ ] End game dialog shows correct winner
- [ ] Can navigate back to lobby after game ends
- [ ] All animations play smoothly
- [ ] No crashes or errors in console

---

## Troubleshooting

**Issue:** Game doesn't start
- **Fix:** Make sure all players are "ready" (green checkmark)

**Issue:** Can't submit word
- **Fix:** Check word is 3+ characters with no spaces

**Issue:** Voting doesn't work
- **Fix:** Make sure to select a player first, then click "Cast Vote"

**Issue:** Game stuck on a phase
- **Fix:** Timer should auto-advance - check console for errors

---

Enjoy testing! 🎮

