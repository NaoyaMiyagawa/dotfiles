# Playbooks

Copy the matching playbook into the brief verbatim. The child copies its steps into its todo list before it starts.

## Bug fix

1. Reproduce the bug first: a failing test, or a run that shows it. No fix before a reproduction.
2. Trace the symptom back to the first place the system goes wrong. Fix it there, in shared code, after finding every caller.
3. The reproduction now passes. Add the failing test to the suite if it was not one already.
4. If two fixes built on the same assumption fail, write the assumption down and test it directly before a third.

## Feature

1. Name the data shape first: the types, what is stored, what crosses a process or API boundary.
2. Build to the approved mockup. Anything visible it does not show goes back to the user.
3. Prove it on the real artifact, not only in unit tests: drive the app the way a user would.
4. Update the feature doc to describe current behaviour.

## UI change

1. Find the approved mockup. Without one, render options and wait for the user's pick.
2. Reuse the repo's shared components (tooltips, buttons, pickers) before writing new ones.
3. Screenshot before and after at the user's real window size and put them side by side in the PR body.

## Refactor

1. State the behaviour that must not change, and find the tests that pin it. Add one where none does.
2. Migrate every caller and delete the old path in the same PR.
3. The same tests pass before and after, unedited.

## Chore or dependency update

1. Read the changelog between the two versions. List breaking changes that touch this repo.
2. Run the full suite. A failure caused by the update gets fixed on the branch. An unrelated one gets reported.

## Flake fix

1. Reproduce the flake: run the test in a loop, under load if needed, until it fails. Record the fail rate.
2. Find what the test races against. Wait on the condition, never on a timer.
3. Show the loop passing at least as many runs as it took to fail before.
