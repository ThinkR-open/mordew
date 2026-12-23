# The calls of the development loop: pick the one you need and change the
# name, do not source the file. Each add_*() stops rather than replace a
# file, and prints the files it created.

## Add something to the server

# A tool: a function that the model calls.
# Creates R/tool_<name>.R and tests/testthat/test-tool_<name>.R.
# To write: the title, the description, the arguments, the body, the tests.
mordew::add_tool(
  name = "name_of_tool"
)

# A resource: content that the client reads at a URI, such as a table.
# Creates R/resource_<name>.R and tests/testthat/test-resource_<name>.R.
# To write: the title, the description, the content, the test.
mordew::add_resource(
  name = "name_of_resource"
)

# A prompt: a message that the user picks in the client.
# Creates R/prompt_<name>.R, inst/mordew/prompts/<name>.md and
# tests/testthat/test-prompt_<name>.R.
# To write: the title, the description, the text in the .md, the test.
mordew::add_prompt(
  name = "name_of_prompt"
)

# An app: an HTML page that the client shows with the result of a tool.
# Creates R/app_<name>.R, inst/app/<name>.html and
# tests/testthat/test-app_<name>.R.
# To write: the title, the description, draw() in the .html, and on the
# tool the tag that the call prints.
mordew::add_app(
  name = "name_of_app"
)

# A widget: the same with an htmlwidget, such as a plotly chart, without
# JavaScript.
# Creates R/widget_<name>.R, R/app_<name>_page.R and their tests, and adds
# htmlwidgets and htmltools to the Imports.
# To write: the function that draws, the title and the description of the
# page, the test, and on the tool the tags that the call prints.
mordew::add_widget(
  name = "name_of_widget"
)

# A skill: instructions that tell the model how to use several tools.
# Creates inst/mordew/skills/<name>/SKILL.md.
# To write: the description and the steps.
mordew::add_skill(
  name = "name-of-skill"
)

## After each change

# Write the registry of the server, R/mordew_registry.R, from the roxygen
# blocks: without it the server keeps the old definitions
devtools::document()

# Run the tests
devtools::test()

## Try it

# Talk to a model that has the tools: gives the command of a Claude Code
# session. With an ellmer chat: run_dev(chat = ellmer::chat_anthropic())
mordew::run_dev(
  client = "claude"
)

# See the apps and the widgets in a browser, without a model
mordew::preview_apps()

# Write mordewexample.json, the configuration that connects Claude Code to
# the installed package. It holds paths of this machine: git ignores it.
mordew::add_mcp_client_config()

# Fill the evals with questions your users ask, and the calls they should get
usethis::edit_file("dev/evals.R")
