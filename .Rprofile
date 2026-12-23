# IDE sessions can start outside a Pixi shell. rig activates the R library
# separately through .Renviron and the rvenv startup package.
local({
  root <- Sys.getenv("PIXI_PROJECT_ROOT", unset = getwd())
  bin <- file.path(root, ".pixi", "envs", "default", "bin")
  rbin <- file.path(root, ".rvenv", "bin")
  if (file.exists(file.path(bin, "python"))) {
    Sys.setenv(
      RETICULATE_PYTHON = file.path(bin, "python"),
      RETICULATE_USE_MANAGED_VENV = "no",
      CMDSTAN = file.path(bin, "cmdstan"),
      QUARTO_R = rbin,
      QUARTO_PYTHON = file.path(bin, "python"),
      QUARTO_DENO = file.path(bin, "deno")
    )
    if (!nzchar(Sys.getenv("PIXI_PROJECT_ROOT"))) {
      Sys.setenv(PATH = paste(rbin, bin, Sys.getenv("PATH"), sep = .Platform$path.sep))
    }
  }
})
