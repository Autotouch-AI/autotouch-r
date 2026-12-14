autotouch_default_base_url <- "https://app.autotouch.ai/api"
autotouch_pkg_version <- "0.1.0"

autotouch_client <- function(
  api_key = Sys.getenv("AUTOTOUCH_API_KEY"),
  base_url = Sys.getenv("AUTOTOUCH_BASE_URL", unset = "https://app.autotouch.ai/api"),
  timeout = 30,
  user_agent = NULL,
  transport = NULL
) {
  if (!is.character(api_key) || length(api_key) != 1L || is.na(api_key)) {
    stop("`api_key` must be a single non-empty character string.", call. = FALSE)
  }
  api_key <- trimws(api_key)
  if (!nzchar(api_key)) {
    stop(
      "`api_key` is required (pass `api_key` or set AUTOTOUCH_API_KEY).",
      call. = FALSE
    )
  }

  if (is.null(base_url) || !is.character(base_url) || length(base_url) != 1L ||
      is.na(base_url) || !nzchar(trimws(base_url))) {
    base_url <- autotouch_default_base_url
  } else {
    base_url <- sub("/+$", "", trimws(base_url))
  }

  if (!is.numeric(timeout) || length(timeout) != 1L || is.na(timeout) || timeout <= 0) {
    stop("`timeout` must be a single positive number.", call. = FALSE)
  }

  if (is.null(user_agent)) {
    user_agent <- paste0("autotouch-r/", autotouch_pkg_version)
  } else if (!is.character(user_agent) || length(user_agent) != 1L ||
             is.na(user_agent) || !nzchar(user_agent)) {
    stop("`user_agent` must be NULL or a single non-empty character string.", call. = FALSE)
  }

  if (!is.null(transport) && !is.function(transport)) {
    stop("`transport` must be NULL or a function(method, url, headers, body).", call. = FALSE)
  }

  structure(
    list(
      api_key = api_key,
      base_url = base_url,
      timeout = as.numeric(timeout),
      user_agent = user_agent,
      transport = transport
    ),
    class = "autotouch_client"
  )
}

print.autotouch_client <- function(x, ...) {
  cat("<autotouch_client>\n", sep = "")
  cat("  base_url:   ", x$base_url, "\n", sep = "")
  cat("  timeout:    ", x$timeout, "s\n", sep = "")
  cat("  user_agent: ", x$user_agent, "\n", sep = "")
  cat("  api_key:    <redacted>\n", sep = "")
  invisible(x)
}

assert_client <- function(client) {
  if (!inherits(client, "autotouch_client")) {
    stop("`client` must be created with `autotouch_client()`.", call. = FALSE)
  }
  invisible(client)
}

require_non_empty_id <- function(id, arg_name) {
  if (!is.character(id) || length(id) != 1L || is.na(id) || !nzchar(trimws(id))) {
    stop(sprintf("`%s` must be a single non-empty character string.", arg_name), call. = FALSE)
  }
  trimws(id)
}

normalize_ids <- function(ids, arg_name) {
  if (!is.character(ids) || length(ids) == 0L) {
    stop(sprintf("`%s` must be a non-empty character vector.", arg_name), call. = FALSE)
  }
  cleaned <- trimws(ids[!is.na(ids)])
  cleaned <- cleaned[nzchar(cleaned)]
  if (length(cleaned) == 0L) {
    stop(sprintf("`%s` must contain at least one non-empty ID.", arg_name), call. = FALSE)
  }
  cleaned
}

encode_path_segment <- function(segment) {
  utils::URLencode(segment, reserved = TRUE)
}

as_json_object <- function(x) {
  if (length(x) == 0L) {
    return(structure(list(), names = character(0)))
  }
  x
}

as_json_array <- function(x) {
  if (is.list(x)) {
    return(unname(x))
  }
  I(as.character(x))
}

default_curl_transport <- function(timeout) {
  function(method, url, headers, body) {
    h <- curl::new_handle()
    curl::handle_setheaders(h, .list = as.list(headers))
    curl::handle_setopt(h, customrequest = method, timeout = as.integer(ceiling(timeout)))
    if (!is.null(body)) {
      body_raw <- charToRaw(enc2utf8(body))
      curl::handle_setopt(h, copypostfields = body_raw, postfieldsize = length(body_raw))
    }
    res <- curl::curl_fetch_memory(url, handle = h)
    list(
      status_code = as.integer(res$status_code),
      content = res$content
    )
  }
}

extract_error_message <- function(decoded, raw_text, status_code) {
  if (is.list(decoded)) {
    for (field in c("detail", "message", "error")) {
      val <- decoded[[field]]
      if (!is.null(val)) {
        if (is.character(val) && length(val) == 1L && nzchar(val)) {
          return(val)
        }
        return(as.character(jsonlite::toJSON(val, auto_unbox = TRUE)))
      }
    }
  }
  trimmed <- trimws(raw_text)
  if (nzchar(trimmed)) {
    return(trimmed)
  }
  sprintf("HTTP %d error", status_code)
}

autotouch_request <- function(client, method, path, body = NULL) {
  assert_client(client)

  url <- paste0(client$base_url, path)
  headers <- c(
    Authorization = paste0("Bearer ", client$api_key),
    Accept = "application/json",
    "User-Agent" = client$user_agent
  )

  encoded_body <- NULL
  if (!is.null(body)) {
    headers["Content-Type"] <- "application/json"
    encoded_body <- as.character(
      jsonlite::toJSON(as_json_object(body), auto_unbox = TRUE, null = "null")
    )
  }

  transport_fn <- if (is.null(client$transport)) {
    default_curl_transport(client$timeout)
  } else {
    client$transport
  }

  res <- transport_fn(method = method, url = url, headers = headers, body = encoded_body)
  status_code <- as.integer(res$status_code)

  raw_text <- ""
  if (!is.null(res$content)) {
    if (is.raw(res$content)) {
      raw_text <- rawToChar(res$content)
      Encoding(raw_text) <- "UTF-8"
    } else if (is.character(res$content)) {
      raw_text <- paste(res$content, collapse = "\n")
    }
  }

  decoded <- NULL
  if (nzchar(trimws(raw_text))) {
    decoded <- tryCatch(
      jsonlite::fromJSON(raw_text, simplifyVector = FALSE),
      error = function(e) NULL
    )
  }

  if (is.na(status_code) || status_code < 200L || status_code >= 300L) {
    detail <- extract_error_message(decoded, raw_text, status_code)
    err_msg <- sprintf(
      "Autotouch API error (%s %s -> HTTP %d): %s",
      method, url, status_code, detail
    )
    cond <- structure(
      list(
        message = err_msg,
        status = status_code,
        method = method,
        url = url,
        detail = detail,
        body = if (!is.null(decoded)) decoded else raw_text
      ),
      class = c("autotouch_api_error", "error", "condition")
    )
    stop(cond)
  }

  if (!nzchar(trimws(raw_text))) {
    return(list())
  }
  if (is.null(decoded) && !identical(trimws(raw_text), "null")) {
    stop(
      sprintf("Failed to parse JSON response from %s %s.", method, path),
      call. = FALSE
    )
  }
  decoded
}

autotouch_check_auth <- function(client) {
  autotouch_request(client, "GET", "/auth/check")
}
