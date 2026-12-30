# autotouch

R client for the [Autotouch AI](https://www.autotouch.ai) REST API.

Autotouch is the outbound harness that puts account research, buying signals, verified emails and mobile numbers, multichannel sequences, a parallel dialer (up to 6 lines at once), and a unified inbox in one workspace—so both AI agents and reps work from the full context, whether you automate outreach or keep rep approval in the loop.

## Installation

Install from a GitHub release tarball:

```r
install.packages(
  "https://github.com/Autotouch-AI/autotouch-r/releases/download/v0.1.0/autotouch_0.1.0.tar.gz",
  repos = NULL,
  type = "source"
)
```

Or install from source:

```r
# install.packages("remotes")
remotes::install_github("Autotouch-AI/autotouch-r")
```

## Quick Start

```r
library(autotouch)

client <- autotouch_client(api_key = Sys.getenv("AUTOTOUCH_API_KEY"))

# Verify API key and scopes
auth <- autotouch_check_auth(client)

# Create, retrieve, update, and add contact channels on a lead
lead <- autotouch_create_lead(client, list(
  email = "alex@acme.example",
  first_name = "Alex",
  last_name = "Rivera",
  title = "VP of Sales",
  company_name = "Acme Corp"
))

fetched <- autotouch_get_lead(client, lead$id)

# PUT /leads/{id} accepts scalar profile fields only
autotouch_update_lead(client, lead$id, list(
  title = "SVP of Sales",
  lead_status = "qualified"
))

# Merge emails or phone numbers via POST /leads/{id}/contact-channels
autotouch_add_lead_contact_channels(
  client,
  lead$id,
  emails = c("alex.rivera@acme.example"),
  phones = c("+14155550199")
)

# Query and delete leads
leads_page <- autotouch_query_leads(client, search = "acme", limit = 25L)
autotouch_delete_leads(client, ids = c(lead$id))

# Create, retrieve, update, query, and delete companies
company <- autotouch_create_company(client, list(
  name = "Acme Corp",
  domain = "acme.example",
  employee_count = 150
))

got_company <- autotouch_get_company(client, company$id)

# PATCH /companies/{id} omits immutable domain
autotouch_update_company(client, company$id, list(
  industry = "B2B Software",
  employee_count = 175
))

companies_page <- autotouch_query_companies(client, search = "Acme", limit = 25L)
autotouch_delete_companies(client, ids = c(company$id))
```

## Supported Endpoints

- `GET /auth/check` — `autotouch_check_auth()`
- `POST /leads/` — `autotouch_create_lead()`
- `GET /leads/{id}` — `autotouch_get_lead()`
- `PUT /leads/{id}` — `autotouch_update_lead()`
- `POST /leads/{id}/contact-channels` — `autotouch_add_lead_contact_channels()`
- `POST /leads/query` — `autotouch_query_leads()`
- `POST /leads/delete` — `autotouch_delete_leads()`
- `POST /companies/` — `autotouch_create_company()`
- `GET /companies/{id}` — `autotouch_get_company()`
- `PATCH /companies/{id}` — `autotouch_update_company()`
- `POST /companies/query` — `autotouch_query_companies()`
- `POST /companies/delete` — `autotouch_delete_companies()`

## Links

- Website: https://www.autotouch.ai
- API Quickstart: https://www.autotouch.ai/docs/api/quickstart
- Issues: https://github.com/Autotouch-AI/autotouch-r/issues

## License

MIT
