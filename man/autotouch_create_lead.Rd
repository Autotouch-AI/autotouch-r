\name{autotouch_create_lead}
\alias{autotouch_create_lead}
\title{Create a Lead}
\description{
Calls \code{POST /leads/} to create a new lead in Autotouch.
}
\usage{
autotouch_create_lead(client, lead)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{lead}{A named list of lead fields (for example \code{email},
\code{first_name}, \code{last_name}, \code{title}, \code{company_name}).}
}
\value{
A named list representing the created lead returned by \code{POST /leads/}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"lead_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_create_lead(client, list(email = "alex@acme.example"))
}
