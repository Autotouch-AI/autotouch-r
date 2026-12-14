\name{autotouch_query_companies}
\alias{autotouch_query_companies}
\title{Query and Paginate Companies}
\description{
Calls \code{POST /companies/query} to search, filter, sort, and paginate
companies.
}
\usage{
autotouch_query_companies(
  client,
  search = NULL,
  qualified_only = FALSE,
  limit = 25L,
  offset = NULL,
  cursor = NULL,
  filter = NULL,
  sort = NULL,
  order = NULL,
  include_memory = NULL,
  columns = NULL,
  extra = NULL
)
}
\arguments{
\item{client}{An \code{autotouch_client} created by
\code{\link{autotouch_client}}.}
\item{search}{Optional free-text search string.}
\item{qualified_only}{Logical indicating whether to return only qualified
companies. Defaults to \code{FALSE}.}
\item{limit}{Positive integer maximum number of companies to return. Defaults
to \code{25L}.}
\item{offset}{Optional integer offset for offset pagination.}
\item{cursor}{Optional pagination cursor returned by a previous query.}
\item{filter}{Optional structured filter object (named list).}
\item{sort}{Optional field name to sort by.}
\item{order}{Optional sort direction (\code{"asc"} or \code{"desc"}).}
\item{include_memory}{Optional logical indicating whether to include account
memory.}
\item{columns}{Optional character vector of column names to include.}
\item{extra}{Optional named list of additional top-level JSON fields.}
}
\value{
A named list parsed from the JSON response returned by
\code{POST /companies/query}.
}
\examples{
mock <- function(method, url, headers, body) {
  list(status_code = 200L, content = charToRaw('{"companies":[]}'))
}
client <- autotouch_client(api_key = "example-key", transport = mock)
autotouch_query_companies(client, search = "Acme", limit = 10L)
}
