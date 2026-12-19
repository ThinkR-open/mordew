# Run during development.

mordew::add_tool(
  name = "name_of_tool"
)

mordew::add_resource(
  name = "name_of_resource"
)

mordew::add_prompt(
  name = "name_of_prompt"
)

mordew::add_app(
  name = "name_of_app"
)

mordew::add_widget(
  name = "name_of_widget"
)

mordew::add_skill(
  name = "name-of-skill"
)

mordew::add_mcp_client_config()

# Fill the evals with questions your users ask, and the calls they should get
usethis::edit_file("dev/evals.R")
