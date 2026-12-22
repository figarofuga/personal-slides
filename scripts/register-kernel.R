root <- Sys.getenv("PIXI_PROJECT_ROOT")
prefix <- Sys.getenv("CONDA_PREFIX")
stopifnot(nzchar(root), nzchar(prefix))
status <- IRkernel::installspec(
  user = FALSE, prefix = prefix, name = "ir", displayname = "R (Pixi + rig)"
)
stopifnot(status == 0)
spec_path <- file.path(prefix, "share/jupyter/kernels/ir/kernel.json")
spec <- jsonlite::read_json(spec_path, simplifyVector = FALSE)
spec$argv[[1]] <- file.path(root, ".rvenv/bin/R")
spec$env <- as.list(Sys.getenv(c(
  "PIXI_PROJECT_ROOT", "CONDA_PREFIX", "RETICULATE_PYTHON",
  "RETICULATE_USE_MANAGED_VENV", "CMDSTAN", "QUARTO_R", "QUARTO_PYTHON"
)))
spec$env$PATH <- paste(file.path(root, ".rvenv/bin"), file.path(prefix, "bin"),
                       "${PATH}", sep = .Platform$path.sep)
jsonlite::write_json(spec, spec_path, auto_unbox = TRUE, pretty = TRUE)
