\name{autotouch_add_lead_contact_channels}
\alias{autotouch_add_lead_contact_channels}
\title{Add Contact Channels to a Lead}
\description{
Calls \code{POST /leads/{id}/contact-channels} to merge one or more email
addresses and/or phone numbers onto an existing lead without overwriting
existing channels.
}
\usage{
autotouch_add_lead_contact_channels(
  client,
  lead_id,
  emails = NULL,
  phones = NULL
)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{lead_id}{Character string identifying the lead.}
\item{emails}{Optional character vector or list of structured email objects to
add to the lead.}
\item{phones}{Optional character vector or list of structured phone objects to
add to the lead.}
}
\value{
A named list parsed from the JSON response returned by
\code{POST /leads/{id}/contact-channels}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"lead_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_add_lead_contact_channels(
  client,
  "lead_1",
  emails = c("alt@acme.example"),
  phones = c("+14155550199")
)
}
