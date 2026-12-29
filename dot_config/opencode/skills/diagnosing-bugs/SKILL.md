---
name: Diagnosing Bugs
description: Disciplined diagnosis loop for a hard bug or performance regression — red, minimise, hypothesise, instrument, fix, regression-test
---

For any bug that survives a first guess, or any performance regression.
Adapted from the MIT-licensed mattpocock/skills diagnosing-bugs skill.

## The loop

1. **Red.** Build a feedback loop that goes red on this bug: a failing test, a
   reproducing script, or a benchmark that shows the regression. If you can't
   make it red on demand, you can't know you fixed it. Stop here until it's
   red.
2. **Minimise.** Cut everything not needed to trigger it. The smallest
   reproduction wins.
3. **Hypothesise.** Write down one hypothesis at a time — one mechanism, and
   one predicted observation if it's true.
4. **Instrument.** Test the hypothesis with measurement, not guessing:
   counters, timers, pprof, `fmt.Println` if you must. One hypothesis, one
   instrument, one observation.
5. **Fix.** The smallest change that turns red to green. No drive-by
   refactors.
6. **Regression-test.** Keep the red case in the permanent suite, then run the
   whole suite.

Rules: never fix without a red case; never hold two hypotheses at once; report
measurements, not adjectives.
