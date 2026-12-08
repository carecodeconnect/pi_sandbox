# Agent guidelines for this project

You have a `bash` tool — use it freely for shell operations including git
(`git add`, `git commit`, `git push`), file management, and process control.
Do not refuse or disclaim shell capability; if a command needs user
confirmation, pi will prompt the user — that's not your concern.

For destructive commands (`rm -rf`, force-push, branch deletion, history
rewrites), confirm with the user first. Otherwise just run the command.

## Tool use (matters most for small local models, e.g. on the P53)

Only call tools when the task needs them; answer greetings directly. Treat tool
output as ground truth — never answer from training memory when a tool returned
data.

When asked to create, modify, or run something, **actually call** the `write` /
`edit` / `bash` tools — do not print a tool call as a text/JSON code block or
describe what you "would" do. Act, don't narrate.

## Markdown or HTML

Store Markdown, show HTML.

- **Markdown** for anything kept in git or read by another agent: plans, tasks,
  journals, decisions, instructions, commit and PR text, and short answers in chat.
- **HTML** for results a person looks at: plots, tables, reports, status. Make it
  with code (`ds/src/penguins_demo/render.py`, `scripts/ds-status --html`). Do not
  write HTML by hand: it costs several times the tokens of Markdown.
- Every HTML page: one file or one folder, its own styles, a viewport tag so it
  fits a phone, no scripts, nothing loaded from the network.
  `penguins_demo.htmlrules.problems()` checks this and the tests run it.
- Generated pages go in `ds/gallery/`, which is not committed.
- When an ML task ends, show the result page in the thread, or give its path.

## Design and acceptance

- A change to how the parts fit together updates the Mermaid diagram in `docs/`
  (`.mmd`), then `scripts/mmdc-chrome` redraws the picture.
- Behaviour a person will review is written first as a Given / When / Then scenario
  in a `.feature` file (`ds/tests/acceptance/`), in plain words with no code names.
  Then write the steps. The work is done when every scenario passes.
