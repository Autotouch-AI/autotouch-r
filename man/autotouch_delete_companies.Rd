\name{autotouch_delete_companies}
\alias{autotouch_delete_companies}
\title{Delete Companies by ID}
\description{
Calls \code{POST /companies/delete} using the canonical selection body
\code{{"selection":{"mode":"ids","ids":[...]}}}.
}
\usage{
autotouch_delete_companies(client, ids)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{ids}{Non-empty character vector of company IDs to delete.}
}
\value{
A named list parsed from the JSON response returned by
\code{POST /companies/delete}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"deleted":1}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_delete_companies(client, c("comp_1"))
}
