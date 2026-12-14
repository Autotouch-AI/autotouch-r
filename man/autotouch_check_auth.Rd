\name{autotouch_check_auth}
\alias{autotouch_check_auth}
\title{Verify API Key and Scopes}
\description{
Calls \code{GET /auth/check} to verify the configured Autotouch Developer API
key and inspect granted scopes.
}
\usage{
autotouch_check_auth(client)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
}
\value{
A named list parsed from the JSON response returned by \code{GET /auth/check}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"authenticated":true}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_check_auth(client)
}
