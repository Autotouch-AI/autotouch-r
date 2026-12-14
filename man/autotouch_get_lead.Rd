\name{autotouch_get_lead}
\alias{autotouch_get_lead}
\title{Retrieve a Lead by ID}
\description{
Calls \code{GET /leads/{id}} to retrieve a single lead record.
}
\usage{
autotouch_get_lead(client, lead_id)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{lead_id}{Character string identifying the lead.}
}
\value{
A named list representing the lead returned by \code{GET /leads/{id}}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"lead_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_get_lead(client, "lead_1")
}
