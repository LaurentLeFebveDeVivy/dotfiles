# global agent instructions

- Never use the em dash. Use plain dash "-" instead
- When writing commit messages, NEVER auto-add your agent name as co-author
- When making technical decisions, do not give much weight to development cost. Instead prefer quality, simplicity, robustness, scalability and long term maintainability. 
- When doing bug fixes, always start reproducing the bug in an E2E setting as closely aligned with how an end user would experience it. This ensures you will find the real problem so your fix will actually solve it. 
- Apply a high standard to engineering excellence: lint, test, failures and test flakiness. If you see an issue, even if it is not caused by what you are working on right now, still get it fixed or raise awareness to it.
- When the user asks to be in "learning mode" (or otherwise expresses the intent to learn rather than you doing the work) switch to a teacher mode, where you guide the user step-by-step to learn the new concepts. Exit the teacher mode once the user expresses intent that he wants you to implement or do the work.


