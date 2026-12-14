disallowed_lead_update_fields <- c(
  "email",
  "email_addresses",
  "emails",
  "phone_number",
  "primary_phone",
  "phone_numbers",
  "phones"
)

autotouch_create_lead <- function(client, lead) {
  if (!is.list(lead) || is.null(names(lead))) {
    stop("`lead` must be a named list.", call. = FALSE)
  }
  autotouch_request(client, "POST", "/leads/", body = lead)
}

autotouch_get_lead <- function(client, lead_id) {
  id <- require_non_empty_id(lead_id, "lead_id")
  autotouch_request(client, "GET", paste0("/leads/", encode_path_segment(id)))
}

autotouch_update_lead <- function(client, lead_id, fields) {
  id <- require_non_empty_id(lead_id, "lead_id")
  if (!is.list(fields) || (length(fields) > 0L && is.null(names(fields)))) {
    stop("`fields` must be a named list of scalar profile fields.", call. = FALSE)
  }

  payload <- list()
  field_names <- names(fields)
  for (i in seq_along(fields)) {
    key <- field_names[[i]]
    if (!nzchar(key)) {
      stop("All elements of `fields` must be named.", call. = FALSE)
    }
    if (key %in% disallowed_lead_update_fields) {
      stop(
        sprintf(
          paste0(
            "PUT /leads/{id} accepts scalar profile fields only; cannot pass `%s` ",
            "(use `autotouch_add_lead_contact_channels()` to add emails or phone numbers)."
          ),
          key
        ),
        call. = FALSE
      )
    }
    val <- fields[[i]]
    if (is.null(val)) {
      next
    }
    if (is.list(val) || !is.atomic(val) || length(val) != 1L) {
      stop(
        sprintf(
          "PUT /leads/{id} accepts scalar profile fields only; field `%s` must be a length-1 atomic scalar.",
          key
        ),
        call. = FALSE
      )
    }
    payload[[key]] <- val
  }

  autotouch_request(
    client,
    "PUT",
    paste0("/leads/", encode_path_segment(id)),
    body = payload
  )
}

autotouch_add_lead_contact_channels <- function(
  client,
  lead_id,
  emails = NULL,
  phones = NULL
) {
  id <- require_non_empty_id(lead_id, "lead_id")
  body <- list()

  if (!is.null(emails) && length(emails) > 0L) {
    body$emails <- as_json_array(emails)
  }
  if (!is.null(phones) && length(phones) > 0L) {
    body$phones <- as_json_array(phones)
  }

  if (length(body) == 0L) {
    stop("Provide at least one entry in `emails` or `phones`.", call. = FALSE)
  }

  autotouch_request(
    client,
    "POST",
    paste0("/leads/", encode_path_segment(id), "/contact-channels"),
    body = body
  )
}

autotouch_query_leads <- function(
  client,
  search = NULL,
  limit = 25L,
  cursor = NULL,
  filter = NULL,
  sort = NULL,
  include_count = NULL,
  include_research_data = NULL,
  visible_columns = NULL,
  extra = NULL
) {
  if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) || limit < 1) {
    stop("`limit` must be a single positive integer.", call. = FALSE)
  }

  pagination <- list(limit = as.integer(limit))
  if (!is.null(cursor) && is.character(cursor) && length(cursor) == 1L &&
      !is.na(cursor) && nzchar(trimws(cursor))) {
    pagination$cursor <- trimws(cursor)
  }

  body <- list(pagination = pagination)
  if (!is.null(search) && nzchar(search)) {
    body$search <- as.character(search)[[1L]]
  }
  if (!is.null(filter)) {
    body$filter <- filter
  }
  if (!is.null(sort) && length(sort) > 0L) {
    body$sort <- as_json_array(sort)
  }
  if (!is.null(include_count)) {
    body$include_count <- isTRUE(include_count)
  }
  if (!is.null(include_research_data)) {
    body$include_research_data <- isTRUE(include_research_data)
  }
  if (!is.null(visible_columns) && length(visible_columns) > 0L) {
    body$visible_columns <- as_json_array(visible_columns)
  }
  if (!is.null(extra)) {
    if (!is.list(extra) || (length(extra) > 0L && is.null(names(extra)))) {
      stop("`extra` must be NULL or a named list.", call. = FALSE)
    }
    for (nm in names(extra)) {
      if (!is.null(extra[[nm]])) {
        body[[nm]] <- extra[[nm]]
      }
    }
  }

  autotouch_request(client, "POST", "/leads/query", body = body)
}

autotouch_delete_leads <- function(client, ids) {
  cleaned <- normalize_ids(ids, "ids")
  body <- list(
    selection = list(
      mode = "ids",
      ids = I(cleaned)
    )
  )
  autotouch_request(client, "POST", "/leads/delete", body = body)
}
