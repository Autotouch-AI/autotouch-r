\name{autotouch_update_lead}
\alias{autotouch_update_lead}
\title{Update Scalar Profile Fields on a Lead}
\description{
Calls \code{PUT /leads/{id}} to update scalar profile fields on an existing
lead. Contact channel fields (emails and phone numbers) and nested values are
rejected; use \code{\link{autotouch_add_lead_contact_channels}} to add emails
or phone numbers.
}
\usage{
autotouch_update_lead(client, lead_id, fields)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{lead_id}{Character string identifying the lead.}
\item{fields}{A named list of length-1 atomic scalar profile fields such as
\code{first_name}, \code{last_name}, \code{title}, \code{company_name},
\code{lead_status}, or \code{notes}.}
}
\value{
A named list representing the updated lead returned by \code{PUT /leads/{id}}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"id":"lead_1"}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_update_lead(client, "lead_1", list(title = "VP of Sales"))
}
