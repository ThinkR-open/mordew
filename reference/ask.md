# Ask the client while a tool, a resource or a prompt runs

`ask()` takes named requests and returns the answers of the client, by
name. When the client has not answered one of them yet, it stops the
call: the server sends the client the requests it has not answered, and
runs the function again from the start once it has. A 2026-07-28 client
gets them in an `input_required` result, with the answers so far in a
signed `requestState`, and calls again; for a 2025-11-25 client, the
server sends each request to the client, waits for the answers, then
runs the function again. The code before `ask()` therefore runs once per
round: it must not change anything.

## Usage

``` r
ask(...)

input_form(message, ...)

input_sample(message, max_tokens = 1000)

input_roots()

can_ask(request)
```

## Arguments

- ...:

  For `ask()`, named requests. For `input_form()`, the fields of the
  form, named, made by the `type_*()` functions that forms take:
  strings, numbers, integers, booleans and choices.

- message:

  The text shown to the user, or sent to the model.

- max_tokens:

  The most tokens the model may write.

- request:

  A request made by `input_form()`, `input_sample()` or `input_roots()`.

## Value

`ask()`: the answers, a named list of the results the client sent:
`action` and `content` for a form, `role`, `content` and `model` for a
text of the model, `roots` for the roots. `can_ask()`: `TRUE` or
`FALSE`. The others: a request.

## Details

`input_form()` asks the user to fill a form, `input_sample()` asks the
model of the client for a text, `input_roots()` asks for the roots of
the client. `can_ask()` tells whether the client declared the capability
a request needs: the server must not send it otherwise.
