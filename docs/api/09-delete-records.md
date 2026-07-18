# Delete records (single + multiple)

> Sources:
> - https://airtable.com/developers/web/api/delete-record
> - https://airtable.com/developers/web/api/delete-multiple-records
> Retrieved: 2026-07-18 (WebFetch + raw HTML verification of the pages' embedded OpenAPI schema)

## Delete record (single)

```
DELETE https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}
```

Deletes a single record.

### Example request

```sh
curl -X DELETE "https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Example response (200)

```json
{
  "deleted": true,
  "id": "rec560UJdUtocSouk"
}
```

---

## Delete multiple records

```
DELETE https://api.airtable.com/v0/{baseId}/{tableIdOrName}
```

From the page's schema (verbatim): "Deletes records given an array of record ids".

### Query parameter

| Parameter | Type | Description (from the page's schema) |
|---|---|---|
| `records` | array of strings | "The recordIds of each record to be deleted." Passed as repeated `records[]=` query parameters. |

### Batch size

NOTE ON THE 10-RECORD LIMIT: the page content retrieved on 2026-07-18 (the embedded
OpenAPI schema in the page HTML) does NOT state an explicit per-request record cap — the
`records` query parameter schema is a plain array with no `maxItems`. The long-standing,
widely-documented Airtable limit is 10 records per delete request; treat 10 as the safe
batch size and verify empirically before relying on anything larger.

### Example request

```sh
curl -X DELETE "https://api.airtable.com/v0/{baseId}/{tableIdOrName}?records[]=rec560UJdUtocSouk&records[]=rec3lbPRG4aVqkeOQ" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Example response (200)

```json
{
  "records": [
    {
      "deleted": true,
      "id": "rec560UJdUtocSouk"
    },
    {
      "deleted": true,
      "id": "rec3lbPRG4aVqkeOQ"
    }
  ]
}
```

Response schema: a required `records` array; each item has required `id` (string, Record
ID) and `deleted` (boolean, constant `true`).
