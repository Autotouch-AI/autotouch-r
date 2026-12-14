\name{autotouch_delete_leads}
\alias{autotouch_delete_leads}
\title{Delete Leads by ID}
\description{
Calls \code{POST /leads/delete} using the canonical selection body
\code{{"selection":{"mode":"ids","ids":[...]}}}.
}
\usage{
autotouch_delete_leads(client, ids)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{ids}{Non-empty character vector of lead IDs to delete.}
}
\value{
A named list parsed from the JSON response returned by
\code{POST /leads/delete}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"deleted":1}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_delete_leads(client, c("lead_1"))
}
