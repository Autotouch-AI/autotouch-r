autotouch_create_company <- function(client, company) {
  if (!is.list(company) || is.null(names(company))) {
    stop("`company` must be a named list.", call. = FALSE)
  }
  payload <- company
  if (!is.null(payload$employee_count)) {
    payload$employee_count <- as.character(payload$employee_count)[[1L]]
  }
  autotouch_request(client, "POST", "/companies/", body = payload)
}

autotouch_get_company <- function(client, company_id) {
  id <- require_non_empty_id(company_id, "company_id")
  autotouch_request(client, "GET", paste0("/companies/", encode_path_segment(id)))
}

autotouch_update_company <- function(client, company_id, fields) {
  id <- require_non_empty_id(company_id, "company_id")
  if (!is.list(fields) || (length(fields) > 0L && is.null(names(fields)))) {
    stop("`fields` must be a named list.", call. = FALSE)
  }
  payload <- fields
  payload$domain <- NULL
  if (!is.null(payload$employee_count)) {
    payload$employee_count <- as.character(payload$employee_count)[[1L]]
  }
  autotouch_request(
    client,
    "PATCH",
    paste0("/companies/", encode_path_segment(id)),
    body = payload
  )
}

autotouch_query_companies <- function(
  client,
  search = NULL,
  qualified_only = FALSE,
  limit = 25L,
  offset = NULL,
  cursor = NULL,
  filter = NULL,
  sort = NULL,
  order = NULL,
  include_memory = NULL,
  columns = NULL,
  extra = NULL
) {
  if (!is.numeric(limit) || length(limit) != 1L || is.na(limit) || limit < 1) {
    stop("`limit` must be a single positive integer.", call. = FALSE)
  }

  body <- list(
    qualified_only = isTRUE(qualified_only),
    limit = as.integer(limit)
  )
  if (!is.null(search) && nzchar(search)) {
    body$search <- as.character(search)[[1L]]
  }
  if (!is.null(offset)) {
    body$offset <- as.integer(offset)[[1L]]
  }
  if (!is.null(cursor) && is.character(cursor) && length(cursor) == 1L &&
      !is.na(cursor) && nzchar(trimws(cursor))) {
    body$cursor <- trimws(cursor)
  }
  if (!is.null(filter)) {
    body$filter <- filter
  }
  if (!is.null(sort) && nzchar(sort)) {
    body$sort <- as.character(sort)[[1L]]
  }
  if (!is.null(order) && nzchar(order)) {
    body$order <- as.character(order)[[1L]]
  }
  if (!is.null(include_memory)) {
    body$include_memory <- isTRUE(include_memory)
  }
  if (!is.null(columns) && length(columns) > 0L) {
    body$columns <- as_json_array(columns)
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

  autotouch_request(client, "POST", "/companies/query", body = body)
}

autotouch_delete_companies <- function(client, ids) {
  cleaned <- normalize_ids(ids, "ids")
  body <- list(
    selection = list(
      mode = "ids",
      ids = I(cleaned)
    )
  )
  autotouch_request(client, "POST", "/companies/delete", body = body)
}
