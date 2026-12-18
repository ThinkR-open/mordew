# Run once, at the start of the project, line by line: fill the values first.

# Install the packages used during development
mordew::install_dev_deps()

# Fill the DESCRIPTION
desc::desc_set(
  Title = "What the Server Does (One Line, Title Case)",
  Description = "What the server does (one paragraph).",
  Version = "0.0.0.9000",
  URL = "https://github.com/OWNER/mordewexample",
  BugReports = "https://github.com/OWNER/mordewexample/issues"
)
desc::desc_set_authors(
  person(
    "First",
    "Last",
    email = "first.last@example.com",
    role = c("aut", "cre")
  )
)

# Choose a license: see ?usethis::use_mit_license for the others
usethis::use_mit_license("First Last")

# Add a README
usethis::use_readme_md()

# Set up git and its remote
usethis::use_git()
usethis::use_git_remote(
  url = "https://github.com/OWNER/mordewexample.git"
)

# Go to the next step
usethis::edit_file("dev/02_dev.R")
