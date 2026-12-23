# Run before deploying, line by line: Docker and Posit Connect are two
# alternatives, pick one.

# Check the package
devtools::check()

# Docker: writes a Dockerfile that serves the package over HTTP
mordew::add_dockerfile()

# Posit Connect: writes _server.yml, which makes {mordew} the engine that
# serves the package, then puts the server online
mordew::add_connect()
rsconnect::deployAPI(
  ".",
  contentCategory = "mcp"
)
