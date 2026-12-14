\name{autotouch_query_leads}
\alias{autotouch_query_leads}
\title{Query and Paginate Leads}
\description{
Calls \code{POST /leads/query} to search, filter, sort, and paginate leads.
}
\usage{
autotouch_query_leads(
  client,
  search = NULL,
  limit = 25L,
  cursor = NULL,
  filter = NULL,
  sort = NULL,
  include_count = NULL,
  include_research_data = NULL,
  visible_columns = NULL,
  extra = NULL
)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{search}{Optional free-text search string.}
\item{limit}{Positive integer page size placed in \code{pagination$limit}.
Defaults to \code{25L}.}
\item{cursor}{Optional pagination cursor returned by a previous query.}
\item{filter}{Optional structured filter object (named list).}
\item{sort}{Optional list of sort specifications.}
\item{include_count}{Optional logical indicating whether to include
\code{total_count}.}
\item{include_research_data}{Optional logical indicating whether to include
research table columns.}
\item{visible_columns}{Optional character vector of visible column names.}
\item{extra}{Optional named list of additional top-level JSON fields.}
}
\value{
A named list parsed from the JSON response returned by
\code{POST /leads/query}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"leads":[]}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_query_leads(client, search = "acme", limit = 10L)
}
