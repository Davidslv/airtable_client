# Airtable Web API — Errors

> Source: https://airtable.com/developers/web/api/errors
> Retrieved: 2026-07-18

## Error semantics

> "The Airtable Web API follows HTTP status code semantics. 2xx codes signify success, 4xx mostly represent user error, 5xx generally correspond to a server error. The error messages will return a JSON-encoded body that contains **error** and **message** fields."

These fields provide the specific error condition and a human-readable message to identify what caused the error.

General guidance from the page:

- User error codes (4xx) generally indicate a client-side issue requiring a review of your request/code.
- Server error codes (5xx) represent problems on Airtable's infrastructure and are automatically logged by Airtable.

## Success code

| Status code | Name | Description |
|---|---|---|
| 200 | OK | Request completed successfully. |

## User error codes (4xx)

| Status code | Error type | Description |
|---|---|---|
| 400 | Bad Request | The request encoding is invalid; the request can't be parsed as a valid JSON. |
| 401 | Unauthorized | Accessing a protected resource without authorization or with invalid credentials. |
| 403 | Forbidden | Accessing a protected resource with API credentials that don't have access to that resource. |
| 404 | NOT_FOUND | Route or resource is not found. This error is returned when the request hits an undefined route, or if the resource doesn't exist (e.g. has been deleted). |
| 413 | Request Entity Too Large | The request exceeded the maximum allowed payload size. |
| 422 | Invalid Request | The request data is invalid. This includes most of the base-specific validations. |
| 429 | Too Many Requests | The API is limited to 5 requests per second per base. Wait 30 seconds before subsequent requests will succeed. |

## Server error codes (5xx)

| Status code | Error type | Description |
|---|---|---|
| 500 | Internal Server Error | The server encountered an unexpected condition. |
| 502 | Bad Gateway | Airtable's servers are restarting or an unexpected outage is in progress. |
| 503 | Service Unavailable | The server could not process your request in time. |

## Enterprise note

For Enterprise users: receiving a **200 OK** response with an empty base array typically signals an Enterprise-level setting blocking API access. Check the organization's integration and development settings, particularly the feature that "restricts third-party access to the API".
