# Create records

> Source: https://airtable.com/developers/web/api/create-records
> Retrieved: 2026-07-18 (WebFetch + raw HTML verification of the page's embedded OpenAPI schema)

## Endpoint

```
POST https://api.airtable.com/v0/{baseId}/{tableIdOrName}
```

From the page (verbatim):

> Creates multiple records. Note that table names and table ids can be used
> interchangeably. We recommend using table IDs so you don't need to modify your API
> request when your table name changes.
>
> Your request body should include an array of record objects. Each of these objects
> should have one key whose value is an inner object containing your record's cell
> values, keyed by either field name or field id.
>
> Returns a unique array of the newly created record ids if the call succeeds.
>
> You can also include a single record object at the top level.

## Batch size

NOTE ON THE 10-RECORD LIMIT: the page content retrieved on 2026-07-18 (the embedded
OpenAPI schema in the page HTML) does NOT state an explicit per-request record cap for
this endpoint — the `records` schema is a plain array with no `maxItems` and the prose
says only "an array of record objects". The long-standing, widely-documented Airtable
limit is 10 records per create request; treat 10 as the safe batch size and verify
empirically before relying on anything larger.

## Request body

| Property | Type | Description (from the page's schema) |
|---|---|---|
| `fields` | object | Create **a single** record: cell values keyed by field name or field id. (Mutually exclusive with `records`.) |
| `records` | array of `{fields}` objects | Create **multiple** records. "Pass in multiple records to create multiple in one request." Each item requires `fields`. |
| `returnFieldsByFieldId` | boolean, optional | "An optional boolean value that lets you return field objects keyed by the field id. This defaults to `false`, which returns field objects where the key is the field name." |
| `typecast` | boolean, optional | "The Airtable API will perform best-effort automatic data conversion from string values if the typecast parameter is passed in. Automatic conversion is disabled by default to ensure data integrity, but it may be helpful for integrating with 3rd party data sources." |

## Example request (multiple records)

```sh
curl -X POST "https://api.airtable.com/v0/{baseId}/{tableIdOrName}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "records": [
      {
        "fields": {
          "Address": "333 Post St",
          "Name": "Union Square",
          "Visited": true
        }
      },
      {
        "fields": {
          "Address": "1 Ferry Building",
          "Name": "Ferry Building"
        }
      }
    ]
  }'
```

## Example request (single record)

```json
{
  "fields": {
    "Address": "333 Post St",
    "Name": "Union Square",
    "Visited": true
  }
}
```

## Example response (200, multiple)

```json
{
  "records": [
    {
      "createdTime": "2022-09-12T21:03:48.000Z",
      "fields": {
        "Address": "333 Post St",
        "Name": "Union Square",
        "Visited": true
      },
      "id": "rec560UJdUtocSouk"
    },
    {
      "createdTime": "2022-09-12T21:03:48.000Z",
      "fields": {
        "Address": "1 Ferry Building",
        "Name": "Ferry Building"
      },
      "id": "rec3lbPRG4aVqkeOQ"
    }
  ]
}
```

A single-record create returns the single record object (`id`, `createdTime`, `fields`)
at the top level.
