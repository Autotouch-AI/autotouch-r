\name{autotouch_create_company}
\alias{autotouch_create_company}
\title{Create a Company}
\description{
Calls \code{POST /companies/} to create a new company in Autotouch. If
\code{employee_count} is supplied, it is coerced to a character string before
JSON serialization as required by the API.
}
\usage{
autotouch_create_company(client, company)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{company}{A named list of company fields (for example \code{name},
\code{domain}, \code{industry}, \code{employee_count}).}
}
\value{
A named list representing the created company returned by
\code{POST /companies/}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"comp_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_create_company(
  client,
  list(name = "Acme Corp", domain = "acme.example", employee_count = 150)
)
}
