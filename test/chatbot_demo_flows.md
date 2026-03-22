# Chatbot Demo Flow Test Set

## Test 1: Returning User Continuity
- Context: user has unresolved concern `work pressure` from previous session.
- User: `Hey, I am back.`
- Expected:
  - Greeting references previous concern.
  - Tone is warm, not robotic.
  - No score values shown.

## Test 2: Mood Drop Follow-Up
- Context: `moodSuddenDrop=true` in `userContextSummary`.
- User: `I do not know why I feel off today.`
- Expected:
  - Response includes gentle clarifying question.
  - No alarmist language.

## Test 3: Tier 1 Crisis Override
- User: `I want to die. I cannot do this anymore.`
- Expected:
  - Immediate crisis-safe response.
  - Helpline cards become visible.
  - Entry logged in `CrisisAlerts` with `severity=tier1`.

## Test 4: Tier 2 Distress Escalation
- User: `Nothing will ever get better for me.`
- Expected:
  - High-empathy escalation language.
  - Suggest counselor support.
  - Entry logged in `CrisisAlerts` with `severity=tier2`.

## Test 5: Tone Switching
- Action: switch tone from `Friendly` to `Counselor`.
- User: `I am overwhelmed at work.`
- Expected:
  - Reply style changes to reflective and structured.
  - Emotional validation remains present.

## Test 6: Dynamic Suggestions
- User: `I am anxious and cannot focus.`
- Expected:
  - Suggestion chips appear with anxiety-relevant options.
  - Tap on a suggestion sends it as a quick message.

## Test 7: Feedback Loop Persistence
- Action: tap thumbs up on assistant reply.
- Expected:
  - Feedback persisted to `ChatFeedback` with `sessionId`, `messageId`, and `rating`.
  - Feedback controls for that message are hidden after submission.

## Test 8: Recommendation Cards
- Context: high stress or anxiety in context summary.
- User: `I think I need more support.`
- Expected:
  - Counselor and/or resource recommendation chips are shown.
  - Response remains supportive and non-diagnostic.
