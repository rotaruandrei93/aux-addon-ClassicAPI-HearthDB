# aux-addon

WoW 1.12.1 (Turtle WoW) addon. The client runs Lua 5.0: `for k, v in t`, `table.getn`, no `#`, at most 32 upvalues per function.

- Checks: `sh tests/install_lua.sh` once (Ubuntu 24.04), then `sh tests/run.sh`.
- The owner wants finished updates pushed straight to `main`, without a pull request. Run the checks first and never force-push.
- Releasing: bump `## Version:` in `aux-addon.toc` and add a `## [<version>] - <date>` section to `CHANGELOG.md` in the same push. `.github/workflows/release.yml` then tags it and publishes the zip. A push without a version bump publishes nothing.
