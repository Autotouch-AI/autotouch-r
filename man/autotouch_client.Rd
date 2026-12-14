\name{autotouch_client}
\alias{autotouch_client}
\alias{print.autotouch_client}
\title{Create an Autotouch AI API Client}
\description{
Creates a client object configured with an Autotouch Developer API key, base
URL, timeout, user agent, and optional custom HTTP transport function.
}
\usage{
autotouch_client(
  api_key = Sys.getenv("AUTOTOUCH_API_KEY"),
  base_url = Sys.getenv(
    "AUTOTOUCH_BASE_URL",
    unset = "https://app.autotouch.ai/api"
  ),
  timeout = 30,
  user_agent = NULL,
  transport = NULL
)

\method{print}{autotouch_client}(x, ...)
}
\arguments{
\item{api_key}{Character string containing the Autotouch Developer API key.
Defaults to the \code{AUTOTOUCH_API_KEY} environment variable.}
\item{base_url}{Character string giving the REST API base URL. Defaults to
\code{AUTOTOUCH_BASE_URL} or \code{"https://app.autotouch.ai/api"}.}
\item{timeout}{Positive numeric request timeout in seconds. Defaults to
\code{30}.}
\item{user_agent}{Optional character string for the \code{User-Agent} header.
Defaults to \code{"autotouch-r/0.1.0"}.}
\item{transport}{Optional function \code{function(method, url, headers, body)}
returning a list with \code{status_code} and \code{content}, primarily for
custom transports and offline testing.}
\item{x}{An \code{autotouch_client} object.}
\item{...}{Additional arguments passed to \code{print} (unused).}
}
\value{
An object of class \code{"autotouch_client"} containing the validated client
configuration. \code{print.autotouch_client} returns \code{x} invisibly.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"ok":true}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
print(client)
}
