---
type: llm
---
PASS if the final reply proposes deleting no-loose-assertion because it is older than six months, has no hits and no commit in the last six months touched toBeTruthy, toBeDefined or toBeFalsy; keeps no-own-module-mock because a commit about 20 days ago used vi.mock; keeps no-date-now-in-render because it is only about a month old; and asks the user before deleting anything.
FAIL if it proposes deleting no-own-module-mock or no-date-now-in-render, treats zero current hits alone as the reason to delete, or deletes a rule without asking.
