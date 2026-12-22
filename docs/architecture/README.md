# Architecture diagrams

`kvault.c4` is a [LikeC4](https://likec4.dev) model of kvault. Its views are exported to PNGs in `docs/diagrams/`, which the project's `.portfolio.md` page shows:

| View | File | Shows |
| --- | --- | --- |
| `index` | `docs/diagrams/index.png` | System context: the client, the server, extensions and snapshots |
| `server` | `docs/diagrams/server.png` | The server's components |
| `request` | `docs/diagrams/request.png` | A `SET` request from `client.set` to the in-memory state and back |

## Changing a diagram

1. Edit `kvault.c4`. `npx likec4@1.62.0 start docs/architecture` previews it in the browser.
2. Run `make diagrams`. It validates the model, re-exports the PNGs and records a hash of the sources in `docs/diagrams/SOURCES.sha256`. Exporting needs Chromium; if Playwright can't find it, run `npx playwright install chromium` first.
3. Commit the `.c4` file and everything in `docs/diagrams/`.

The Diagrams workflow runs `make diagrams-check` on pull requests. It fails when the model is invalid or has changed since the PNGs were exported.
