# Workspace rules

- Follow the root AGENTS.md. Use independently created source and synthetic data.
- Never hardcode a library name in RPG static SQL; the build supplies DFTRDBCOL.
- Do not add build steps for a new standalone program. Place it in the correct directory.
- Never access IBM i or execute deployment without the human developer's separate action.
- Explain assumptions and test cases; do not assert unverified compile/run success.
