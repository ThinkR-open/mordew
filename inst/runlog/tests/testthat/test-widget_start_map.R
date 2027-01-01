test_that("start_map draws a marker for each route", {
  map <- start_map(
    route_starts()
  )
  expect_s3_class(
    map,
    "leaflet"
  )
  expect_length(
    map$x$calls[[2]]$args[[1]],
    nrow(
      route_starts()
    )
  )
})
