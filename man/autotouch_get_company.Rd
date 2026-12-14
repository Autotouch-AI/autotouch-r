\name{autotouch_get_company}
\alias{autotouch_get_company}
\title{Retrieve a Company by ID}
\description{
Calls \code{GET /companies/{id}} to retrieve a single company record.
}
\usage{
autotouch_get_company(client, company_id)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{company_id}{Character string identifying the company.}
}
\value{
A named list representing the company returned by \code{GET /companies/{id}}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"comp_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_get_company(client, "comp_1")
}
