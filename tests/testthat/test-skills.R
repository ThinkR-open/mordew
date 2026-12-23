write_skill_file <- function(
  dir,
  path,
  text
) {
  file <- file.path(
    dir,
    path
  )
  dir.create(
    dirname(
      file
    ),
    recursive = TRUE,
    showWarnings = FALSE
  )
  writeBin(
    charToRaw(
      text
    ),
    file
  )
}

skill_md <- function(
  name,
  description = "Review the runs of a week."
) {
  paste0(
    "---\nname: ",
    name,
    "\ndescription: ",
    description,
    "\nlicense: MIT\n---\n\nCall summarise_runs on the week.\n"
  )
}

local_skills <- function(
  ...,
  env = parent.frame()
) {
  dir <- withr::local_tempdir(
    .local_envir = env
  )
  files <- list(
    ...
  )
  for (path in names(files)) {
    write_skill_file(
      dir,
      path,
      files[[path]]
    )
  }
  dir
}

test_that("read_skills() gives the entry of each skill: its frontmatter and every file with its digest and size", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/examples/week.md" = "Week 12: 42 km.\n"
  )

  expect_identical(
    read_skills(
      dir
    ),
    list(
      "skill://weekly-review/SKILL.md" = list(
        uri = "skill://weekly-review/SKILL.md",
        frontmatter = list(
          name = "weekly-review",
          description = "Review the runs of a week.",
          license = "MIT"
        ),
        resources = list(
          list(
            uri = "skill://weekly-review/SKILL.md",
            digest = "sha256:ff24a7fa4e081c38fda2353081c6e469436bb3628e2da403a541b4c17162051e",
            size = 115
          ),
          list(
            uri = "skill://weekly-review/examples/week.md",
            digest = "sha256:c7cd33b9185b72e62e032a8d77f45aa426bcf2f23c8e7b529b4d463c335be87b",
            size = 16
          )
        )
      )
    )
  )
})

test_that("read_skills() keeps the folders above a skill as the prefix of its URI, and lists a nested skill on its own too", {
  dir <- local_skills(
    "runlog/weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "runlog/weekly-review/pace/SKILL.md" = skill_md(
      "pace"
    )
  )
  skills <- read_skills(
    dir
  )

  expect_named(
    skills,
    c(
      "skill://runlog/weekly-review/SKILL.md",
      "skill://runlog/weekly-review/pace/SKILL.md"
    ),
    ignore.order = TRUE
  )
  expect_identical(
    vapply(
      skills[["skill://runlog/weekly-review/SKILL.md"]]$resources,
      `[[`,
      "",
      "uri"
    ),
    c(
      "skill://runlog/weekly-review/SKILL.md",
      "skill://runlog/weekly-review/pace/SKILL.md"
    )
  )
})

test_that("read_skills() keeps a list of one item of the frontmatter a list", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = paste0(
      "---\nname: weekly-review\n",
      "description: Review the runs of a week.\n",
      "allowed-tools: [Read]\n---\n\nCall summarise_runs on the week.\n"
    )
  )

  expect_identical(
    read_skills(
      dir
    )[["skill://weekly-review/SKILL.md"]]$frontmatter[["allowed-tools"]],
    list(
      "Read"
    )
  )
})

test_that("read_skills() reads the name of a skill as text, whatever YAML makes of it", {
  dir <- local_skills(
    "yes/SKILL.md" = skill_md(
      "yes"
    ),
    "123/SKILL.md" = skill_md(
      "123"
    ),
    "0x1f/SKILL.md" = skill_md(
      "0x1f"
    )
  )

  expect_identical(
    vapply(
      read_skills(
        dir
      ),
      function(skill) {
        skill$frontmatter$name
      },
      ""
    ),
    c(
      "skill://0x1f/SKILL.md" = "0x1f",
      "skill://123/SKILL.md" = "123",
      "skill://yes/SKILL.md" = "yes"
    )
  )
})

test_that("read_skills() stops on a skill without frontmatter, name or description", {
  expect_error(
    read_skills(
      local_skills(
        "weekly-review/SKILL.md" = "Call summarise_runs.\n"
      )
    ),
    "`skill://weekly-review`: SKILL.md must begin with YAML frontmatter between two `---` lines.",
    fixed = TRUE
  )
  for (name in c("week", "Weekly-review", "weekly--review", "-weekly")) {
    expect_error(
      read_skills(
        local_skills(
          "weekly-review/SKILL.md" = skill_md(
            name
          )
        )
      ),
      "`skill://weekly-review`: the `name` of a skill is the name of its folder, made of 1 to 64 lowercase letters, digits and single hyphens.",
      fixed = TRUE
    )
  }
  expect_error(
    read_skills(
      local_skills(
        "weekly-review/SKILL.md" = "---\nname: weekly-review\n---\n"
      )
    ),
    "`skill://weekly-review`: the `description` of a skill is a text of 1 to 1024 characters.",
    fixed = TRUE
  )
})

test_that("read_skills() stops on a file of a skill it cannot read, and names it", {
  skip_on_os(
    "windows"
  )
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )
  file.symlink(
    "/nonexistent/zzz",
    file.path(
      dir,
      "weekly-review",
      "broken.txt"
    )
  )

  expect_error(
    read_skills(
      dir
    ),
    "`skill://weekly-review`: the file `broken.txt` cannot be read.",
    fixed = TRUE
  )
})

test_that("read_skills() stops on a skill over the limits of the extension: 512 files or 16 MiB", {
  many <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )
  file.create(
    file.path(
      many,
      "weekly-review",
      paste0(
        "week-",
        1:512,
        ".md"
      )
    )
  )
  large <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/runs.csv" = strrep(
      "x",
      16 * 1024^2
    )
  )

  for (dir in c(many, large)) {
    expect_error(
      read_skills(
        dir
      ),
      "`skill://weekly-review`: a skill holds at most 512 files and 16 MiB.",
      fixed = TRUE
    )
  }
})

test_that("server_identity() reads the skills of inst/mordew/skills/", {
  path <- local_dev_package()
  dir <- file.path(
    path,
    "inst",
    "mordew",
    "skills"
  )
  write_skill_file(
    dir,
    "weekly-review/SKILL.md",
    skill_md(
      "weekly-review"
    )
  )
  identity <- server_identity(
    "runlog"
  )

  expect_identical(
    identity[c(
      "skills",
      "skill_dir"
    )],
    list(
      skills = read_skills(
        dir
      ),
      skill_dir = normalizePath(
        dir,
        winslash = "/"
      )
    )
  )
})

skills_front <- function(
  env = parent.frame()
) {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/runs.csv" = "week,km\n12,42\n",
    "weekly-review/examples/week.md" = "Week 12: 42 km.\n",
    env = env
  )
  writeBin(
    as.raw(
      c(
        0x89,
        0x50,
        0x4e,
        0x47,
        0x00
      )
    ),
    file.path(
      dir,
      "weekly-review",
      "chart.png"
    )
  )
  in_process_front(
    env = env,
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )
}

test_that("server/discover declares the skills extension when the server has skills, and keeps them out of its identity", {
  front <- skills_front()
  result <- front_respond(
    modern_request(
      "server/discover"
    ),
    front
  )$result

  expect_identical(
    result$capabilities$extensions,
    list(
      "io.modelcontextprotocol/tasks" = empty_object(),
      "io.modelcontextprotocol/skills" = list(
        directoryRead = TRUE
      )
    )
  )
  expect_identical(
    names(
      result[["_meta"]][["io.modelcontextprotocol/serverInfo"]]
    ),
    c(
      "name",
      "version"
    )
  )
})

test_that("skills/list gives the entry of every skill, and skills/get the entry of one, both for an hour for everyone", {
  front <- skills_front()
  skill <- front$server$skills[["skill://weekly-review/SKILL.md"]]

  expect_identical(
    front_respond(
      modern_request(
        "skills/list"
      ),
      front
    )$result[c(
      "skills",
      "ttlMs",
      "cacheScope",
      "resultType"
    )],
    list(
      skills = list(
        skill
      ),
      ttlMs = 3600000L,
      cacheScope = "public",
      resultType = "complete"
    )
  )
  expect_identical(
    front_respond(
      modern_request(
        "skills/get",
        '"uri":"skill://weekly-review/SKILL.md",'
      ),
      front
    )$result[c(
      "skill",
      "ttlMs",
      "cacheScope"
    )],
    list(
      skill = skill,
      ttlMs = 3600000L,
      cacheScope = "public"
    )
  )
})

test_that("skills/get answers -32602 to a URI that is not a skill of the server", {
  front <- skills_front()

  for (params in c('"uri":"skill://monthly-review/SKILL.md",', "")) {
    expect_identical(
      front_text(
        modern_request(
          "skills/get",
          params
        ),
        front
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The server serves no skill at this URI."}}'
    )
  }
})

test_that("resources/read gives a file of a skill as it is: text when it is UTF-8 text, base64 otherwise", {
  front <- skills_front()

  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/SKILL.md",'
      ),
      front
    )$result$contents,
    list(
      list(
        uri = "skill://weekly-review/SKILL.md",
        mimeType = "text/markdown",
        text = skill_md(
          "weekly-review"
        )
      )
    )
  )
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/runs.csv",'
      ),
      front
    )$result$contents,
    list(
      list(
        uri = "skill://weekly-review/runs.csv",
        mimeType = "text/csv",
        text = "week,km\n12,42\n"
      )
    )
  )
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/chart.png",'
      ),
      front
    )$result$contents,
    list(
      list(
        uri = "skill://weekly-review/chart.png",
        mimeType = "image/png",
        blob = "iVBORwA="
      )
    )
  )
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/../weekly-review/SKILL.md",'
      ),
      front
    )$error$code,
    -32602
  )
})

test_that("resources/directory/read lists the files and the folders right inside a folder of a skill", {
  front <- skills_front()
  read_dir <- function(uri) {
    front_respond(
      modern_request(
        "resources/directory/read",
        paste0(
          '"uri":"',
          uri,
          '",'
        )
      ),
      front
    )$result
  }

  expect_identical(
    read_dir(
      "skill://weekly-review"
    )[c(
      "resources",
      "ttlMs",
      "cacheScope",
      "resultType"
    )],
    list(
      resources = list(
        list(
          uri = "skill://weekly-review/SKILL.md",
          name = "SKILL.md",
          mimeType = "text/markdown"
        ),
        list(
          uri = "skill://weekly-review/chart.png",
          name = "chart.png",
          mimeType = "image/png"
        ),
        list(
          uri = "skill://weekly-review/runs.csv",
          name = "runs.csv",
          mimeType = "text/csv"
        ),
        list(
          uri = "skill://weekly-review/examples",
          name = "examples",
          mimeType = "inode/directory"
        )
      ),
      ttlMs = 3600000L,
      cacheScope = "public",
      resultType = "complete"
    )
  )
  expect_identical(
    read_dir(
      "skill://weekly-review/examples"
    )$resources,
    list(
      list(
        uri = "skill://weekly-review/examples/week.md",
        name = "week.md",
        mimeType = "text/markdown"
      )
    )
  )
})

test_that("resources/directory/read answers -32602 to a URI that is not a folder of a skill", {
  front <- skills_front()

  for (params in c(
    '"uri":"skill://weekly-review/SKILL.md",',
    '"uri":"skill://monthly-review",',
    '"uri":"skill://weekly-review/..",',
    ""
  )) {
    expect_identical(
      front_text(
        modern_request(
          "resources/directory/read",
          params
        ),
        front
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The server serves no directory at this URI."}}'
    )
  }
})

test_that("a server without skills, and a uri that is an array, get the errors of the protocol", {
  front <- in_process_front(
    runlog_server
  )

  expect_identical(
    c(
      front_text(
        modern_request(
          "resources/directory/read",
          '"uri":"skill://weekly-review",'
        ),
        front
      ),
      front_text(
        modern_request(
          "resources/read",
          '"uri":["skill://a","skill://b"],'
        ),
        skills_front()
      )
    ),
    c(
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The server serves no directory at this URI."}}',
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Invalid params"}}'
    )
  )
})

test_that("a file of a skill deleted after the start is not found, and leaves the listing of its folder", {
  front <- skills_front()
  unlink(
    file.path(
      front$server$skill_dir,
      "weekly-review",
      "runs.csv"
    )
  )

  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/runs.csv",'
      ),
      front
    )$error[c(
      "code",
      "message"
    )],
    list(
      code = -32602,
      message = "Resource not found: skill://weekly-review/runs.csv"
    )
  )
  expect_identical(
    vapply(
      answered(
        modern_request(
          "resources/directory/read",
          '"uri":"skill://weekly-review",'
        ),
        front
      )$result$resources,
      `[[`,
      "",
      "name"
    ),
    c(
      "SKILL.md",
      "chart.png",
      "examples"
    )
  )
})

test_that("a file of a skill is read at a URI that encodes it another way", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/café.md" = "Coffee run.\n"
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/caf%c3%a9.md",'
      ),
      front
    )$result$contents[[1]]$text,
    "Coffee run.\n"
  )
})

test_that("a resource of the package cannot take the URI of a file of a skill", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )

  expect_error(
    check_skill_uris(
      c(
        runlog_server,
        list(
          skills = read_skills(
            dir
          ),
          skill_dir = dir
        )
      ),
      list(
        "skill://weekly-review/SKILL.md" = list(
          fun = "review"
        )
      )
    ),
    "`skill://weekly-review/SKILL.md` is the URI of a resource and of a file of a skill.",
    fixed = TRUE
  )
})

test_that("read_skills() names the skill whose frontmatter is not YAML fields", {
  expect_error(
    read_skills(
      local_skills(
        "weekly-review/SKILL.md" = "---\nname: [weekly\n---\n\nReview.\n"
      )
    ),
    "`skill://weekly-review`: its frontmatter is not valid YAML",
    fixed = TRUE
  )
  expect_error(
    read_skills(
      local_skills(
        "weekly-review/SKILL.md" = "---\nweekly-review\n---\n\nReview.\n"
      )
    ),
    "`skill://weekly-review`: its frontmatter must be YAML fields, such as `name:`.",
    fixed = TRUE
  )
})

test_that("skill_type() gives the type of the text files a skill often holds, whatever the case of their extension", {
  dir <- local_skills(
    "icon.SVG" = "<svg/>",
    "run.js" = "run()",
    "style.css" = "a {}",
    "config.yaml" = "a: 1",
    "notes.MD" = "Notes."
  )

  expect_identical(
    vapply(
      file.path(
        dir,
        c(
          "icon.SVG",
          "run.js",
          "style.css",
          "config.yaml",
          "notes.MD"
        )
      ),
      skill_type,
      "",
      USE.NAMES = FALSE
    ),
    c(
      "image/svg+xml",
      "text/javascript",
      "text/css",
      "application/yaml",
      "text/markdown"
    )
  )
})

test_that("resources/directory/read does not list the folders above a skill", {
  dir <- local_skills(
    "runlog/weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )
  front <- new_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_identical(
    front_respond(
      modern_request(
        "resources/directory/read",
        '"uri":"skill://runlog",'
      ),
      front
    )$error$code,
    -32602
  )
})

test_that("a file of a skill has a percent-encoded URI, read back to the same file", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/examples/my week.md" = "Week 12: 42 km.\n"
  )
  skills <- read_skills(
    dir
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = skills,
        skill_dir = dir
      )
    )
  )
  uri <- "skill://weekly-review/examples/my%20week.md"

  expect_contains(
    vapply(
      skills[["skill://weekly-review/SKILL.md"]]$resources,
      `[[`,
      "",
      "uri"
    ),
    uri
  )
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        paste0(
          '"uri":"',
          uri,
          '",'
        )
      ),
      front
    )$result$contents[[1]]$text,
    "Week 12: 42 km.\n"
  )
})

test_that("a file of a skill whose name holds a percent sign has a URI that encodes it", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/%41.md" = "Percent file.\n",
    "weekly-review/A.md" = "Real A.\n"
  )
  skills <- read_skills(
    dir
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = skills,
        skill_dir = dir
      )
    )
  )
  uri <- "skill://weekly-review/%2541.md"

  expect_contains(
    vapply(
      skills[["skill://weekly-review/SKILL.md"]]$resources,
      `[[`,
      "",
      "uri"
    ),
    uri
  )
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        paste0(
          '"uri":"',
          uri,
          '",'
        )
      ),
      front
    )$result$contents[[1]]$text,
    "Percent file.\n"
  )
})

test_that("resources/read gives a JSON file of a skill as application/json, in text", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/paces.json" = '{"easy": "6:00"}\n'
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/paces.json",'
      ),
      front
    )$result$contents,
    list(
      list(
        uri = "skill://weekly-review/paces.json",
        mimeType = "application/json",
        text = '{"easy": "6:00"}\n'
      )
    )
  )
})

test_that("resources/read gives a text file of a skill with another extension as text/plain", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/notes.txt" = "Easy week.\n"
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/notes.txt",'
      ),
      front
    )$result$contents,
    list(
      list(
        uri = "skill://weekly-review/notes.txt",
        mimeType = "text/plain",
        text = "Easy week.\n"
      )
    )
  )
})

test_that("resources/read gives the text of a file of a skill as UTF-8", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    ),
    "weekly-review/notes.md" = "Café ☕\n"
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_identical(
    Encoding(
      answered(
        modern_request(
          "resources/read",
          '"uri":"skill://weekly-review/notes.md",'
        ),
        front
      )$result$contents[[1]]$text
    ),
    "UTF-8"
  )
})

test_that("resources/read gives a binary file of a skill in base64 on one line", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )
  writeBin(
    as.raw(
      rep(
        c(
          0,
          255
        ),
        100
      )
    ),
    file.path(
      dir,
      "weekly-review",
      "runs.bin"
    )
  )
  front <- in_process_front(
    c(
      runlog_server,
      list(
        skills = read_skills(
          dir
        ),
        skill_dir = dir
      )
    )
  )

  expect_no_match(
    answered(
      modern_request(
        "resources/read",
        '"uri":"skill://weekly-review/runs.bin",'
      ),
      front
    )$result$contents[[1]]$blob,
    "\n",
    fixed = TRUE
  )
})

test_that("add_skill() writes a SKILL.md that the server reads", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )

  add_skill(
    "weekly-review",
    mordew_wd = path
  )

  expect_identical(
    read_skills(
      file.path(
        path,
        "inst",
        "mordew",
        "skills"
      )
    )[["skill://weekly-review/SKILL.md"]]$frontmatter,
    list(
      name = "weekly-review",
      description = "TODO: what the skill does, and when the model should use it."
    )
  )
})

test_that("add_skill() writes the name of the skill between quotes", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )

  add_skill(
    "yes",
    mordew_wd = path
  )

  expect_identical(
    readLines(
      file.path(
        path,
        "inst",
        "mordew",
        "skills",
        "yes",
        "SKILL.md"
      )
    )[[2]],
    'name: "yes"'
  )
})

test_that("add_skill() refuses a name that is not the name of a skill, and writes nothing", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  files <- list.files(
    path,
    recursive = TRUE
  )

  for (name in c("Bad_Skill", "", "../../outside")) {
    expect_error(
      add_skill(
        name,
        mordew_wd = path
      ),
      "is not the name of a skill",
      fixed = TRUE
    )
  }
  expect_identical(
    list.files(
      path,
      recursive = TRUE
    ),
    files
  )
})

test_that("add_skill() refuses a skill that already exists", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  add_skill(
    "weekly-review",
    mordew_wd = path
  )

  expect_error(
    add_skill(
      "weekly-review",
      mordew_wd = path
    ),
    "SKILL.md already exists",
    fixed = TRUE
  )
})

test_that("create_mordew() adds a skill in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_skill
          )
        )
      },
      as.list(
        parse(
          file.path(
            path,
            "dev",
            "02_dev.R"
          )
        )
      )
    ),
    quote(
      mordew::add_skill(
        name = "name-of-skill"
      )
    )
  )
})

test_that("mcp_server() serves the skills of a folder", {
  dir <- local_skills(
    "weekly-review/SKILL.md" = skill_md(
      "weekly-review"
    )
  )

  expect_identical(
    mcp_server(
      "runlog",
      "0.1.0",
      "Answers about runs.",
      skills = dir
    )$server[c(
      "skills",
      "skill_dir"
    )],
    list(
      skills = read_skills(
        dir
      ),
      skill_dir = normalizePath(
        dir
      )
    )
  )
})

test_that("add_skill() refuses a folder that is not a package, and writes nothing", {
  path <- tempfile()

  expect_error(
    add_skill(
      "weekly-review",
      mordew_wd = path
    ),
    "is not a package: it has no DESCRIPTION.",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      path
    )
  )
})
