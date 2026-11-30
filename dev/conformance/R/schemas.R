#' JSON Schema 2020-12 tool
#'
#' Tool with JSON Schema 2020-12 features.
#'
#' @param name A name.
#' @param address An address.
#' @param contactMethod How to contact: phone or email.
#' @param phone A phone number.
#' @param email An email address.
#' @mcpTool
#' @mcpType name type_string(required = FALSE)
#' @mcpType address type_object(street = type_string(required = FALSE), city = type_string(required = FALSE), .required = FALSE)
#' @mcpType contactMethod type_enum(c("phone", "email"), required = FALSE)
#' @mcpType phone type_string(required = FALSE)
#' @mcpType email type_string(required = FALSE)
#' @mcpSchema list(
#'   `$schema` = "https://json-schema.org/draft/2020-12/schema",
#'   `$defs` = list(
#'     address = list(
#'       `$anchor` = "addressDef",
#'       type = "object",
#'       properties = list(street = list(type = "string"), city = list(type = "string"))
#'     )
#'   ),
#'   allOf = list(list(anyOf = list(list(required = list("phone")), list(required = list("email"))))),
#'   `if` = list(properties = list(contactMethod = list(const = "phone")), required = list("contactMethod")),
#'   then = list(required = list("phone")),
#'   `else` = list(required = list("email"))
#' )
#' @mcpReturns text
#' @export
json_schema_2020_12_tool <- function(
  name = NULL,
  address = NULL,
  contactMethod = NULL,
  phone = NULL,
  email = NULL
) {
  "JSON Schema 2020-12 tool called."
}

#' Header parameter
#'
#' Echoes a region, which the client mirrors in the Mcp-Param-Region
#' header.
#'
#' @param region A region.
#' @mcpTool
#' @mcpType region type_string()
#' @mcpHeader region Region
#' @mcpReturns text
#' @export
test_header_param <- function(
  region
) {
  region
}
