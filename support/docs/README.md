# Dependency Diagram

[FLOW] The diagram keeps the `app/lib/flow/` node and the LocalFlow grid. On a merge, keep this file and the `.d2` and `.svg` beside it.

From the repository root, generate the SVG with [D2](https://d2lang.com):

```sh
d2 --theme 201 --layout elk --pad 32 support/docs/dependency-hierarchy.d2 support/docs/dependency-hierarchy.svg
```

The `.d2` file sets the canvas to `#121212`. The committed SVG also has a 32px grid of 1px white lines at 3.5% opacity (`local-flow-grid`), the same grid as the LocalFlow theme. D2 does not draw that grid, so re-rendering replaces it and the pattern has to be put back.
