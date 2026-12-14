\name{autotouch_update_company}
\alias{autotouch_update_company}
\title{Update Mutable Fields on a Company}
\description{
Calls \code{PATCH /companies/{id}} to update mutable fields on an existing
company. The immutable \code{domain} field is automatically omitted and
\code{employee_count} is coerced to a string when present.
}
\usage{
autotouch_update_company(client, company_id, fields)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{company_id}{Character string identifying the company.}
\item{fields}{A named list of mutable company fields such as \code{name},
\code{industry}, \code{employee_count}, \code{phone}, or \code{location}.}
}
\value{
A named list representing the updated company returned by
\code{PATCH /companies/{id}}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"comp_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_update_company(
  client,
  "comp_1",
  list(industry = "B2B Software", employee_count = 175)
)
}
