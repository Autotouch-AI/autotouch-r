make_recorder <- function(status_code = 200L, response_json = '{"ok":true}') {
  state <- new.env(parent = emptyenv())
  state$requests <- list()

  transport <- function(method, url, headers, body) {
    state$requests[[length(state$requests) + 1L]] <- list(
      method = method,
      url = url,
      headers = headers,
      body = body
    )
    list(
      status_code = as.integer(status_code),
      content = charToRaw(response_json)
    )
  }

  list(
    transport = transport,
    last = function() state$requests[[length(state$requests)]]
  )
}

test_that("autotouch_client validates inputs and masks api_key on print", {
  expect_error(autotouch_client(api_key = ""), "api_key")
  expect_error(autotouch_client(api_key = "k", timeout = 0), "timeout")

  rec <- make_recorder()
  client <- autotouch_client(
    api_key = "at_secret_value",
    base_url = "https://custom.autotouch.ai/api/",
    transport = rec$transport
  )
  expect_s3_class(client, "autotouch_client")
  expect_identical(client$base_url, "https://custom.autotouch.ai/api")

  printed <- paste(utils::capture.output(print(client)), collapse = "\n")
  expect_match(printed, "<redacted>")
  expect_false(grepl("at_secret_value", printed, fixed = TRUE))
})

test_that("autotouch_check_auth sends GET /auth/check with Bearer header", {
  rec <- make_recorder(
    response_json = '{"authenticated":true,"scopes":["leads:read"]}'
  )
  client <- autotouch_client(api_key = "at_key_123", transport = rec$transport)

  res <- autotouch_check_auth(client)
  expect_true(isTRUE(res$authenticated))

  req <- rec$last()
  expect_identical(req$method, "GET")
  expect_identical(req$url, "https://app.autotouch.ai/api/auth/check")
  expect_identical(unname(req$headers["Authorization"]), "Bearer at_key_123")
  expect_identical(unname(req$headers["Accept"]), "application/json")
  expect_false("Content-Type" %in% names(req$headers))
  expect_null(req$body)
})

test_that("lead endpoints cover create, get, scalar-only update, contact-channels, query, delete", {
  rec <- make_recorder(response_json = '{"id":"lead_1"}')
  client <- autotouch_client(api_key = "at_key_123", transport = rec$transport)

  # POST /leads/
  autotouch_create_lead(client, list(
    email = "alex@acme.example",
    first_name = "Alex",
    last_name = "Rivera"
  ))
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/")
  expect_identical(unname(req$headers["Content-Type"]), "application/json")
  parsed <- jsonlite::fromJSON(req$body, simplifyVector = FALSE)
  expect_identical(parsed$email, "alex@acme.example")

  # GET /leads/{id}
  autotouch_get_lead(client, "lead/1")
  req <- rec$last()
  expect_identical(req$method, "GET")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/lead%2F1")

  # PUT /leads/{id} scalar fields only
  autotouch_update_lead(client, "lead_1", list(
    title = "VP Sales",
    lead_status = "qualified"
  ))
  req <- rec$last()
  expect_identical(req$method, "PUT")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/lead_1")
  parsed <- jsonlite::fromJSON(req$body, simplifyVector = FALSE)
  expect_identical(parsed$title, "VP Sales")
  expect_identical(parsed$lead_status, "qualified")

  for (bad_field in c(
    "email", "email_addresses", "emails",
    "phone_number", "primary_phone", "phone_numbers", "phones"
  )) {
    bad_payload <- list("x")
    names(bad_payload) <- bad_field
    expect_error(
      autotouch_update_lead(client, "lead_1", bad_payload),
      "scalar profile fields only"
    )
  }
  expect_error(
    autotouch_update_lead(client, "lead_1", list(custom_fields = list(tier = "A"))),
    "length-1 atomic scalar"
  )

  # POST /leads/{id}/contact-channels (single elements remain JSON arrays)
  autotouch_add_lead_contact_channels(
    client,
    "lead_1",
    emails = c("alt@acme.example"),
    phones = c("+14155550199")
  )
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/lead_1/contact-channels")
  expect_match(req$body, '"emails":\\["alt@acme.example"\\]')
  expect_match(req$body, '"phones":\\["\\+14155550199"\\]')
  expect_error(
    autotouch_add_lead_contact_channels(client, "lead_1"),
    "Provide at least one entry"
  )

  # POST /leads/query
  autotouch_query_leads(
    client,
    search = "acme",
    limit = 10L,
    cursor = "cur_1",
    include_count = TRUE
  )
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/query")
  parsed <- jsonlite::fromJSON(req$body, simplifyVector = FALSE)
  expect_identical(parsed$search, "acme")
  expect_identical(parsed$pagination$limit, 10L)
  expect_identical(parsed$pagination$cursor, "cur_1")
  expect_true(isTRUE(parsed$include_count))

  # POST /leads/delete (canonical selection body with JSON array even for 1 ID)
  autotouch_delete_leads(client, c("lead_1"))
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/leads/delete")
  expect_match(req$body, '"mode":"ids"')
  expect_match(req$body, '"ids":\\["lead_1"\\]')
  expect_error(autotouch_delete_leads(client, character(0)), "non-empty")
})

test_that("company endpoints cover create, get, patch omitting domain, query, delete", {
  rec <- make_recorder(response_json = '{"id":"comp_1"}')
  client <- autotouch_client(api_key = "at_key_123", transport = rec$transport)

  # POST /companies/ (employee_count coerced to JSON string)
  autotouch_create_company(client, list(
    name = "Acme Corp",
    domain = "acme.example",
    employee_count = 150
  ))
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/companies/")
  expect_match(req$body, '"employee_count":"150"')

  # GET /companies/{id}
  autotouch_get_company(client, "comp_1")
  req <- rec$last()
  expect_identical(req$method, "GET")
  expect_identical(req$url, "https://app.autotouch.ai/api/companies/comp_1")

  # PATCH /companies/{id} omits domain and stringifies employee_count
  autotouch_update_company(client, "comp_1", list(
    domain = "ignored.example",
    industry = "B2B SaaS",
    employee_count = 200
  ))
  req <- rec$last()
  expect_identical(req$method, "PATCH")
  expect_identical(req$url, "https://app.autotouch.ai/api/companies/comp_1")
  parsed <- jsonlite::fromJSON(req$body, simplifyVector = FALSE)
  expect_null(parsed$domain)
  expect_identical(parsed$industry, "B2B SaaS")
  expect_match(req$body, '"employee_count":"200"')

  # POST /companies/query
  autotouch_query_companies(client, search = "Acme", limit = 15L)
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/companies/query")
  parsed <- jsonlite::fromJSON(req$body, simplifyVector = FALSE)
  expect_identical(parsed$search, "Acme")
  expect_identical(parsed$limit, 15L)
  expect_false(isTRUE(parsed$qualified_only))

  # POST /companies/delete
  autotouch_delete_companies(client, c("comp_1", "comp_2"))
  req <- rec$last()
  expect_identical(req$method, "POST")
  expect_identical(req$url, "https://app.autotouch.ai/api/companies/delete")
  expect_match(req$body, '"mode":"ids"')
  expect_match(req$body, '"ids":\\["comp_1","comp_2"\\]')
})

test_that("non-2xx responses signal structured autotouch_api_error conditions", {
  rec <- make_recorder(
    status_code = 401L,
    response_json = '{"detail":"Invalid API key"}'
  )
  client <- autotouch_client(api_key = "bad_key", transport = rec$transport)

  err <- tryCatch(
    autotouch_check_auth(client),
    autotouch_api_error = function(e) e
  )
  expect_s3_class(err, "autotouch_api_error")
  expect_identical(err$status, 401L)
  expect_identical(err$detail, "Invalid API key")
  expect_match(conditionMessage(err), "HTTP 401")
  expect_match(conditionMessage(err), "Invalid API key")
})
