# Playbooks

Copy the matching playbook into the brief verbatim. The child copies the playbook steps into its todo list before starting.

## Bug fix

1. Reproduce the bug first with a failing test or a run that shows it. Do not write a fix before you reproduce the bug.
2. Trace the symptom back to the first place the system goes wrong. Find every caller, then fix the cause in shared code.
3. Verify that the reproduction now passes. Add the reproduction as a test in the suite if it is not already a test.
4. If two fixes built on the same assumption fail, write the assumption down and test it directly before trying a third fix.

## Feature

1. Define the data shape first: the types, what you store, and what crosses a process or API boundary.
2. Build to the approved mockup. Send any visible change not shown in the mockup back to the user.
3. Prove the feature on the real artifact, not only in unit tests. Drive the app the way a user would.
4. Update the feature doc to describe current behaviour.

## UI change

1. Find the approved mockup. If none exists, render options and wait for the user to pick.
2. Reuse the repo's shared components (tooltips, buttons, pickers) before writing new ones.
3. Capture before and after screenshots at the user's real window size and put them side by side in the PR body.

## Refactor

1. State the behaviour that must not change and find the tests that pin it. Add tests where coverage is missing.
2. Migrate every caller and delete the old path in the same PR.
3. Run those same tests before and after without editing them, and verify they pass.

## Chore or dependency update

1. Read the changelog between the two versions. List every breaking change that touches this repo.
2. Run the full suite. Fix failures caused by the update on this branch. Report unrelated failures.

## Flake fix

1. Reproduce the flake by running the test in a loop, under load if needed, until it fails. Record the fail rate.
2. Find what the test races against. Wait on the condition, never on a timer.
3. Run the loop again and show it passing for at least as many runs as it took to fail before.
