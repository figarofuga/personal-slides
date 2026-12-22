#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT

cat > "$scratch/check.qmd" <<'EOF'
---
title: "Environment check"
format: html
engine: knitr
execute:
  cache: false
  freeze: false
---

```{r}
stopifnot(normalizePath(find.package("ggplot2")) ==
          normalizePath(file.path(Sys.getenv("PIXI_PROJECT_ROOT"), ".rvenv/lib", "ggplot2")))
library(ggplot2)
# Exercise the continuous legend that failed in the mlcausal slides.
ggplot(mtcars, aes(wt, mpg, colour = hp)) +
  geom_point() + scale_colour_gradient2() + facet_grid(~am) + theme_bw()
```

```{python}
import os, sys
assert os.path.samefile(sys.executable, os.environ["RETICULATE_PYTHON"])
import numpy as np
import pandas as pd
assert np.arange(5).sum() == 10
print(pd.DataFrame({"value": [1, 2, 3]}))
```
EOF

QUARTO_R="$project_root/.rvenv/bin" quarto render "$scratch/check.qmd"
test -s "$scratch/check.html"
echo "Quarto execution with R, graphics, and Python: OK"
