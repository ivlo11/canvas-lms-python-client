# Canvas LMS Python Client

[![ci](https://github.com/ivlo11/canvas-lms-python-client/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/ivlo11/canvas-lms-python-client/actions/workflows/ci.yml)

Async Python client library for Canvas LMS API with automatic Link header pagination support.

**Generated from** [Canvas LMS OpenAPI specification](https://github.com/instructure/canvas-lms)

> **Note:** This client is auto-generated from Canvas's OpenAPI spec, ensuring it includes all current endpoints and stays in sync as Canvas adds new features.

## Features

- ✅ **Full-coverage client** - Generated from spec, includes all Canvas API endpoints
- ✅ **Async/await support** - Built with asyncio for Home Assistant integration
- ✅ **Link header pagination** - Automatic handling of Canvas's RFC 8288 pagination
- ✅ **Type-safe** - Pydantic v2 models with full type hints
- ✅ **Up-to-date** - Regenerates automatically when Canvas's spec changes

## Installation

```bash
pdm add "git+https://github.com/ivlo11/canvas-lms-python-client@v0.1.0"
```

### Development Installation

```bash
git clone https://github.com/ivlo11/canvas-lms-python-client
pdm install -G dev
```

## Quick Start

In your own code, to use this library to connect and interact with canvas-lms-python-client,
you can run the following:

```python
import canvas_lms_python_client
from canvas_lms_python_client.models.account import Account
from canvas_lms_python_client.rest import ApiException
from pprint import pprint

# Defining the host is optional and defaults to https://canvas.instructure.com
# See configuration.py for a list of all supported configuration parameters.
configuration = canvas_lms_python_client.Configuration(
    host = "https://canvas.instructure.com"
)

# The client must configure the authentication and authorization parameters
# in accordance with the API server security policy.
# Examples for each auth method are provided below, use the example that
# satisfies your auth use case.

# Configure Bearer authorization (token): bearer
configuration = canvas_lms_python_client.Configuration(
    access_token = os.environ["BEARER_TOKEN"]
)

# Enter a context with an instance of the API client
async with canvas_lms_python_client.ApiClient(configuration) as api_client:
    # Create an instance of the API class
    api_instance = canvas_lms_python_client.AccountsApi(api_client)
    page = 1 # int | The page number to return. Defaults to 1. (optional)
    per_page = 50 # int | The number of items to return per page. Defaults to 10. Maximum is 100. (optional)

    try:
        # List accounts for course admins
        api_response = await api_instance.accounts_course_accounts(page=page, per_page=per_page)
        print("The response of AccountsApi->accounts_course_accounts:\n")
        pprint(api_response)
    except Exception as e:
        print("Exception when calling AccountsApi->accounts_course_accounts: %s\n" % e)

    try:
        # List accounts for course admins
        async for page in api_instance.accounts_course_accounts_paginated(page=page, per_page=per_page)
            print(f"Fetched {len(page)} items")
            for item in page:
                print(f"{item.name} (ID: {item.id})")
    except Exception as e:
        print("Exception when calling AccountsApi->accounts_course_accounts_paginated: %s\n" % e)
```

## Pagination

Canvas uses [RFC 8288 Link headers](https://www.rfc-editor.org/rfc/rfc8288) for pagination. Operations marked with `x-paginated: true` in the spec generate both regular and paginated methods:

### Paginated Method (Recommended)

```python
# Enter a context with an instance of the API client
async with canvas_lms_python_client.ApiClient(configuration) as api_client:
    # Create an instance of the API class
    api_instance = canvas_lms_python_client.AccountsApi(api_client)
    page = 1 # int | The page number to return. Defaults to 1. (optional)
    per_page = 50 # int | The number of items to return per page. Defaults to 10. Maximum is 100. (optional)

    try:
        # List accounts for course admins
        async for page in api_instance.accounts_course_accounts_paginated(page=page, per_page=per_page)
            print(f"Fetched {len(page)} items")
            for item in page:
                print(f"{item.name} (ID: {item.id})")
    except Exception as e:
        print("Exception when calling AccountsApi->accounts_course_accounts_paginated: %s\n" % e)
```

### Single Page (For Testing)

```python
# Enter a context with an instance of the API client
async with canvas_lms_python_client.ApiClient(configuration) as api_client:
    # Create an instance of the API class
    api_instance = canvas_lms_python_client.AccountsApi(api_client)
    page = 1 # int | The page number to return. Defaults to 1. (optional)
    per_page = 50 # int | The number of items to return per page. Defaults to 10. Maximum is 100. (optional)

    try:
        # List accounts for course admins
        api_response = await api_instance.accounts_course_accounts(page=page, per_page=per_page)
        print("The response of AccountsApi->accounts_course_accounts:\n")
        pprint(api_response)
    except Exception as e:
        print("Exception when calling AccountsApi->accounts_course_accounts: %s\n" % e)

```

### All Items

Operations whose pages are lists also generate `<operation>_all`, which yields each item across all pages:

```python
async for account in api_instance.accounts_course_accounts_all(per_page=50):
    print(account.name)
```

### Wrapped List Responses

Some Canvas endpoints wrap each page in an object, for example `{"polls": [...]}`. For these, `_paginated` yields one wrapper model per page, and no `_all` method is generated. Wrappers are named after the Canvas controller and action that return them, so `polls_index_paginated` yields `PollsIndexResponse` pages. Read the list attribute from each page:

```python
async for page in polls_api.polls_index_paginated(per_page=50):
    for poll in page.polls or []:
        print(poll.question)
```

### List Query Parameters

List query parameters are sent in Canvas's bracket form, one `name[]=value` pair per value:

```python
# GET /api/v1/accounts/1/courses?include[]=term&include[]=teachers
await accounts_api.accounts_courses_api(account_id="1", include=["term", "teachers"])
```

### Link Header Relations

Canvas returns five link relations in the Link header:

- `rel="first"` - First page URL
- `rel="next"` - Next page URL (absent on last page)
- `rel="prev"` - Previous page URL (absent on first page)
- `rel="last"` - Last page URL
- `rel="current"` - Current page URL

The `_paginated` methods use `rel="next"` automatically. If you need access to specific relations:

```python
from canvas_lms_python_client.pagination import get_link_by_rel

async with canvas_lms_python_client.ApiClient(configuration) as api_client:
    # Create an instance of the API class
    api_instance = canvas_lms_python_client.AccountsApi(api_client)
    
    try:
        # List accounts for course admins
        api_response = await api_instance.accounts_course_accounts_with_http_info(page=page, per_page=per_page)
        link_header = api_response.headers.get('Link', '')
        
        last_url = get_link_by_rel(link_header, 'last')
        prev_url = get_link_by_rel(link_header, 'prev')
        
        print(f"Last Page: {last_url})")
        print(f"Previous Page: {prev_url})")
    except Exception as e:
        print("Exception when calling AccountsApi->accounts_course_accounts: %s\n" % e)

```

## Pagination Utilities

Direct access to Link header parsing utilities:

```python
from canvas_lms_python_client.pagination import (
    parse_link_header,
    get_link_by_rel,
    get_next_page_url,
)

# Parse all links from header
links = parse_link_header(
    '<https://canvas.instructure.com/api/v1/courses?page=2>; rel="next", '
    '<https://canvas.instructure.com/api/v1/courses?page=10>; rel="last"'
)

for link in links:
    print(f"{link.rel}: {link.url}")

# Get specific relation
next_url = get_link_by_rel(link_header, 'next')
last_url = get_link_by_rel(link_header, 'last')
```

## Configuration

### API Token

Generate an API token from Canvas:
1. Log in to Canvas
2. Go to "Account" → "Settings"
3. Scroll to "Approved Integrations"
4. Click "+ New Access Token"
5. Enter a purpose and create the token

### Python Environment

```bash
# Python 3.11+
python3 --version

# Install dependencies
pdm install

# Development dependencies
pdm install -G dev
```

## Testing

```bash
# Run all tests
pdm run pytest -v

# Run with coverage
pdm run pytest --cov=canvas_lms_python_client --cov-report=html

# Run only the custom (hand-written) tests
pdm run pytest src/canvas_lms_python_client/test/custom -v

# Run specific test
pdm run pytest src/canvas_lms_python_client/test/custom/unit/test_pagination.py -v
```

### Integration Tests

Integration tests live in `src/canvas_lms_python_client/test/custom/integration/`. Every
test there is treated as `@pytest.mark.integration`, with or without its own marker, and is
skipped unless `--integration` is passed. They require a Canvas instance and are written
against the seeded dockerized canvas-lms, so `CANVAS_API_TOKEN` must belong to a seeded
**observer** user (one linked to at least one observee with courses and assignments). If
either variable is unset, the integration tests are skipped with a reason naming it.

Some endpoints (account rubrics, account LTI launch definitions, manageable appointment
groups) cannot be read by an observer. Those admin-scoped tests use `CANVAS_ADMIN_API_TOKEN`,
a token for a seeded account admin, with the same `CANVAS_BASE_URL`. When it is unset, only
the admin-scoped tests are skipped (with a reason naming it); the observer tests still run.
Student-scoped tests use `CANVAS_STUDENT_API_TOKEN`, printed by the seed script's `--tokens`
option; they are skipped the same way when it is unset.
Tests that need seeded data the instance does not have are skipped with a reason naming the
missing data. On an instance seeded with the seed script's `--all`, add `--strict-seeded` to
make those tests fail instead, as CI does. Tests without a token are still skipped.

```bash
# Start the seeded canvas-lms (from the canvas-lms repo)
docker compose up -d

# Run the integration tests as the observer
export CANVAS_BASE_URL="http://canvas.docker"
export CANVAS_API_TOKEN="observer-access-token"
export CANVAS_ADMIN_API_TOKEN="admin-access-token"  # optional
export CANVAS_STUDENT_API_TOKEN="student-access-token"  # optional
pdm run pytest --integration -m integration

# On a fully seeded instance: fail, instead of skip, when seeded data is missing
pdm run pytest --integration --strict-seeded -m integration
```

To run the integration suite the way CI does, against a fresh canvas-lms built from the
pinned commit and seeded with a token for every role, follow
[docs/ci/pipeline.md](docs/ci/pipeline.md#running-the-jobs-locally).

`test_get_contract.py` calls every GET through the generated client as admin, teacher,
observer and student, and fails on any response the client can't parse. For each role it
writes `contract-<role>.json`, with every operation's outcome and the reason for any skip,
and `probes-<role>.jsonl`, the key names and types canvas-lms's `script/api_docs_audit` reads
as evidence. Neither holds response values or tokens.

## Configuration

### Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `CANVAS_BASE_URL` | Canvas instance URL | Yes | - |
| `CANVAS_API_TOKEN` | Canvas API token | Yes | - |
| `CANVAS_ADMIN_API_TOKEN` | Seeded account admin's API token, for admin-scoped integration tests (skipped when unset) | No | - |
| `CANVAS_STUDENT_API_TOKEN` | Seeded student's API token, for student-scoped integration tests (skipped when unset) | No | - |
| `CANVAS_TEACHER_API_TOKEN` | Seeded teacher's API token, for the teacher pass of the GET contract test (skipped when unset) | No | - |
| `CANVAS_CONTRACT_OUTPUT` | Where the GET contract test writes its reports and audit evidence | No | `build/contract` |

## Development

### File Ownership

**Generated by OpenAPI Generator** (overwritten on regeneration):
- `src/canvas_lms_python_client/api/*.py`
- `src/canvas_lms_python_client/docs/*.py`
- `src/canvas_lms_python_client/models/*.py`
- `src/canvas_lms_python_client/test/*.py` (everything at the `test/` root)
- `src/canvas_lms_python_client/api_client.py`
- `src/canvas_lms_python_client/api_response.py`
- `src/canvas_lms_python_client/configuration.py`
- `src/canvas_lms_python_client/exceptions.py`
- `src/canvas_lms_python_client/rest.py`

**Custom, never overwritten**:
- `src/canvas_lms_python_client/test/custom/` (hand-written tests: `conftest.py`, offline
  tests and captured Canvas response fixtures in `unit/`, live-Canvas tests in `integration/`)
- `src/canvas_lms_python_client/pagination.py`
- `src/.openapi-generator-ignore`

### Regenerating the Client

The client is generated from the canvas-lms commit or tag and the generator image pinned
in `generation.lock.yaml`. Check out canvas-lms at that ref, produce the spec there, then
regenerate here:

```bash
# Print the pinned inputs (and check the ref is a full SHA or an existing tag)
scripts/ci/read_lock.py

# In canvas-lms, checked out at CANVAS_LMS_COMMIT
docker compose run --rm web bundle exec rake doc:openapi

# Back here: regenerate src/ with the pinned generator image
scripts/ci/regenerate.sh ../canvas-lms/public/doc/openapi/canvas.openapi.yaml
```

Regenerating from the pinned inputs must leave `git status -- src/` clean; CI's
`spec+drift` job checks exactly that. To move to a newer canvas-lms, see
[Moving the lock file](docs/ci/pipeline.md#moving-the-lock-file).

### CI and releases

[docs/ci/pipeline.md](docs/ci/pipeline.md) describes the CI jobs, the weekly canary and how
to run each job locally. [docs/ci/releasing.md](docs/ci/releasing.md) covers versioning,
the release checklist and the PyPI gate.

## License

MIT License - see [LICENSE](LICENSE) file.

## References

- [Canvas LMS API Documentation](https://canvas.instructure.com/doc/api/index.html)
- [Canvas LMS Repository](https://github.com/instructure/canvas-lms)
- [RFC 8288 (Web Linking)](https://www.rfc-editor.org/rfc/rfc8288)
- [OpenAPI Generator](https://openapi-generator.tech/)

## Troubleshooting

### Import Errors

Ensure you're using Python 3.11+:

```bash
python3 --version  # Should be 3.11 or higher
```

## Contributing

When contributing tests:
1. Follow TDD - write failing test first
2. Watch it fail for the expected reason
3. Implement minimal code to pass
4. Run full test suite: `pdm run pytest`

## Support

For issues related to:
- **Client generation**: Open an issue in this repository
- **Canvas API behavior**: Check [Canvas LMS documentation](https://canvas.instructure.com/doc/api/index.html)
- **Home Assistant integration**: See [Home Assistant Developer Docs](https://developers.home-assistant.io/)
