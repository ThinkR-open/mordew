test_that("a type wraps its JSON Schema and whether it is required", {
  expect_equal(
    type_string(),
    list(
      schema = list(
        type = "string"
      ),
      required = TRUE
    )
  )
})

test_that("a type can be optional and described", {
  expect_equal(
    type_boolean(
      required = FALSE,
      description = "Include trail runs."
    ),
    list(
      schema = list(
        type = "boolean",
        description = "Include trail runs."
      ),
      required = FALSE
    )
  )
})

test_that("type_string() takes a pattern", {
  expect_equal(
    type_string(
      pattern = "^[0-9]+$"
    )$schema,
    list(
      type = "string",
      pattern = "^[0-9]+$"
    )
  )
})

test_that("type_integer() and type_number() take bounds", {
  expect_equal(
    type_integer(
      min = 2015
    )$schema,
    list(
      type = "integer",
      minimum = 2015
    )
  )
  expect_equal(
    type_number(
      min = 0,
      max = 1
    )$schema,
    list(
      type = "number",
      minimum = 0,
      maximum = 1
    )
  )
})

test_that("type_enum() lists its values as a JSON array", {
  expect_equal(
    type_enum(
      c(
        "road",
        "trail",
        "track"
      )
    )$schema,
    list(
      type = "string",
      enum = list(
        "road",
        "trail",
        "track"
      )
    )
  )
})

test_that("type_array() takes the schema of its items", {
  expect_equal(
    type_array(
      type_string()
    )$schema,
    list(
      type = "array",
      items = list(
        type = "string"
      )
    )
  )
})

test_that("type_object() lists its fields and the required ones", {
  expect_equal(
    type_object(
      surface = type_string(),
      year = type_integer(
        required = FALSE
      ),
      .required = FALSE,
      .description = "A filter."
    ),
    list(
      schema = list(
        type = "object",
        properties = list(
          surface = list(
            type = "string"
          ),
          year = list(
            type = "integer"
          )
        ),
        required = list(
          "surface"
        ),
        additionalProperties = FALSE,
        description = "A filter."
      ),
      required = FALSE
    )
  )
})

test_that("type_object() without fields only rejects extra fields", {
  expect_equal(
    type_object()$schema,
    list(
      type = "object",
      additionalProperties = FALSE
    )
  )
})

test_that("type_string() takes a format and bounds on its length", {
  expect_equal(
    type_string(
      format = "date",
      min_length = 10,
      max_length = 10
    )$schema,
    list(
      type = "string",
      format = "date",
      minLength = 10,
      maxLength = 10
    )
  )
})

test_that("type_string() refuses a format that MCP forms do not know", {
  expect_error(
    type_string(
      format = "ipv4"
    ),
    "`format` must be one of: email, uri, date, date-time."
  )
})

test_that("the type constructors refuse the arguments that give a wrong schema, and name them", {
  wrong <- list(
    list(
      quote(type_enum(1:3)),
      "`values` must be distinct strings, without NA."
    ),
    list(
      quote(type_enum(c("road", NA))),
      "`values` must be distinct strings, without NA."
    ),
    list(
      quote(type_enum(c("road", "road"))),
      "`values` must be distinct strings, without NA."
    ),
    list(
      quote(type_integer(min = NA_real_)),
      "`min` must be a whole number."
    ),
    list(
      quote(type_number(max = -Inf)),
      "`max` must be a number."
    ),
    list(
      quote(type_integer(min = 0.5)),
      "`min` must be a whole number."
    ),
    list(
      quote(type_object(type_string())),
      "Every field of `type_object()` needs a name."
    ),
    list(
      quote(type_object(a = 1)),
      "`a` must be a type made by the `type_*()` functions."
    ),
    list(
      quote(type_array(1)),
      "`items` must be a type made by the `type_*()` functions."
    ),
    list(
      quote(type_string(description = 1)),
      "`description` must be a string or NULL."
    ),
    list(
      quote(type_boolean(required = "yes")),
      "`required` must be TRUE or FALSE."
    ),
    list(
      quote(type_string(format = c("email", "uri"))),
      "`format` must be one of: email, uri, date, date-time."
    )
  )

  for (case in wrong) {
    expect_error(
      eval(
        case[[1]]
      ),
      case[[2]],
      fixed = TRUE
    )
  }
})

test_that("type_string() refuses a pattern that does not compile", {
  for (pattern in list(
    "(",
    1
  )) {
    expect_error(
      type_string(
        pattern = pattern
      ),
      "`pattern` must be a regular expression that compiles.",
      fixed = TRUE
    )
  }
})

test_that("type_enum() gives each value its title", {
  expect_equal(
    type_enum(
      c(
        "road",
        "trail"
      ),
      titles = c(
        "Road",
        "Trail"
      )
    )$schema,
    list(
      type = "string",
      oneOf = list(
        list(
          const = "road",
          title = "Road"
        ),
        list(
          const = "trail",
          title = "Trail"
        )
      )
    )
  )
  expect_error(
    type_enum(
      c(
        "road",
        "trail"
      ),
      titles = "Road"
    ),
    "`titles` must have one title per value."
  )
})

test_that("type_enum() writes the titles as the deprecated enumNames on demand", {
  expect_equal(
    type_enum(
      c(
        "road",
        "trail"
      ),
      titles = c(
        "Road",
        "Trail"
      ),
      enum_names = TRUE
    )$schema,
    list(
      type = "string",
      enum = list(
        "road",
        "trail"
      ),
      enumNames = list(
        "Road",
        "Trail"
      )
    )
  )
})

test_that("type_array() takes bounds on its number of items", {
  expect_equal(
    type_array(
      type_enum(
        c(
          "road",
          "trail"
        )
      ),
      min_items = 1,
      max_items = 2
    )$schema,
    list(
      type = "array",
      items = list(
        type = "string",
        enum = list(
          "road",
          "trail"
        )
      ),
      minItems = 1,
      maxItems = 2
    )
  )
})

test_that("type_array() lists titled choices with anyOf, as MCP forms do", {
  expect_equal(
    type_array(
      type_enum(
        "road",
        titles = "Road"
      )
    )$schema$items,
    list(
      anyOf = list(
        list(
          const = "road",
          title = "Road"
        )
      )
    )
  )
})

test_that("the types refuse bounds that are not numbers, or that cross", {
  expect_error(
    type_string(
      min_length = "a"
    ),
    "`min_length` must be a whole number, 0 or more.",
    fixed = TRUE
  )
  expect_error(
    type_string(
      max_length = 1.5
    ),
    "`max_length` must be a whole number, 0 or more.",
    fixed = TRUE
  )
  expect_error(
    type_string(
      min_length = 3,
      max_length = 2
    ),
    "`min_length` must not be above `max_length`.",
    fixed = TRUE
  )
  expect_error(
    type_array(
      type_string(),
      min_items = -1
    ),
    "`min_items` must be a whole number, 0 or more.",
    fixed = TRUE
  )
  expect_error(
    type_integer(
      min = 5,
      max = 1
    ),
    "`min` must not be above `max`.",
    fixed = TRUE
  )
  expect_error(
    type_number(
      max = NA
    ),
    "`max` must be a number.",
    fixed = TRUE
  )
})

test_that("type_enum() refuses an empty set of values", {
  expect_error(
    type_enum(
      character()
    ),
    "`values` must have at least one value.",
    fixed = TRUE
  )
})
