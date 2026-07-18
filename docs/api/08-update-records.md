# Update records (single + multiple + upsert)

> Sources:
> - https://airtable.com/developers/web/api/update-record
> - https://airtable.com/developers/web/api/update-multiple-records
> Retrieved: 2026-07-18 (WebFetch + raw HTML verification of the pages' embedded OpenAPI schema)

## PATCH vs PUT semantics (both endpoints)

From the pages (verbatim):

> A `PATCH` request will only update the fields included in the request. Fields not
> included in the request will be unchanged.
> A `PUT` request will perform a destructive update and clear all unincluded cell values.

---

## Update record (single)

```
PATCH https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}
PUT   https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}
```

From the page (verbatim):

> Updates a single record. Table names and table ids can be used interchangeably.
> We recommend using table IDs so you don't need to modify your API request when your
> table name changes.
> A **PATCH** request will only update the fields you specify, leaving the rest as they
> were.
> A **PUT** request will perform a destructive update and clear all unspecified cell
> values.
>
> Your request body should include a **fields** property whose value is an object
> containing your record's cell values, keyed by either field name or field id.

### Request body

| Property | Type | Required | Description |
|---|---|---|---|
| `fields` | object | yes | Record cell values, keyed by field name or field id |
| `typecast` | boolean | no | Best-effort automatic data conversion from string values when enabled; disabled by default |
| `returnFieldsByFieldId` | boolean | no | Return `fields` keyed by field id instead of field name; defaults to `false` |

### Example request

```sh
curl -X PATCH "https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "fields": {
      "Address": "1 Ferry Building",
      "Name": "Ferry Building",
      "Visited": true
    }
  }'
```

### Example response (200)

```json
{
  "createdTime": "2022-09-12T21:03:48.000Z",
  "fields": {
    "Address": "1 Ferry Building",
    "Name": "Ferry Building",
    "Visited": true
  },
  "id": "rec3lbPRG4aVqkeOQ"
}
```

---

## Update multiple records

```
PATCH https://api.airtable.com/v0/{baseId}/{tableIdOrName}
PUT   https://api.airtable.com/v0/{baseId}/{tableIdOrName}
```

From the page (verbatim):

> Updates records, or upserts them when `performUpsert` is set (see below).

### Batch size

NOTE ON THE 10-RECORD LIMIT: the page content retrieved on 2026-07-18 (the embedded
OpenAPI schema in the page HTML) does NOT state an explicit per-request record cap — the
`records` schema is a plain array with no `maxItems`. The long-standing, widely-documented
Airtable limit is 10 records per update request; treat 10 as the safe batch size and
verify empirically before relying on anything larger.

### Request body

| Property | Type | Required | Description (from the page's schema) |
|---|---|---|---|
| `records` | array | yes | Array of record objects. Each item: `fields` (required, object — cell values keyed by field name/ID) and `id` (string — "The ID of the record to update. Required when **performUpsert** is undefined."). |
| `typecast` | boolean | no | "If set to `true`, Airtable will try to convert string values into the appropriate cell value. This conversion is only performed on a best-effort basis. To ensure your data's integrity, this should only be used when necessary. Defaults to `false` when unset." |
| `returnFieldsByFieldId` | boolean | no | "If set to `true`, records in the API response will key the **fields** object by field ID. Defaults to `false` when unset, which returns **fields** objects keyed by field name." |
| `performUpsert` | object | no | "Enables upsert behavior when set. **fieldsToMergeOn** will be used as an external ID to match records for updates. For records where no match is found, a new Airtable record will be created." |
| `performUpsert.fieldsToMergeOn` | array of strings | yes (inside `performUpsert`) | "An array with at least one and at most three field names or IDs. IDs must uniquely identify a single record. These cannot be computed fields (formulas, lookups, rollups), and must be one of the following types: number, text, long text, single select, multiple select, date." |

### Upsert behavior

From the page (verbatim):

> Set the `performUpsert` property in your request to enable upsert behavior. When
> upserting is enabled, the `id` property of records becomes optional. Records that do
> not include `id` will use the fields chosen by `fieldsToMergeOn` as an external ID to
> match with existing records.
>
> * If zero matches are found, a new record will be created.
> * If one match is found, that record will be updated.
> * If multiple matches are found, the request will fail.
>
> Records that include `id` will ignore `fieldsToMergeOn` and behave as normal updates.
> If no record with the given `id` exists, the request will fail and will not create a
> new record.
> The API response for upsert requests will additionally include `updatedRecords` and
> `createdRecords` arrays, indicating which records in the `records` array already
> existed and were updated, or did not exist and were created, respectively.
>
> Airtable reserves the right to throttle upsert requests differently from the standard
> rate limit throttling policy.

### Example request (PATCH, update only)

```sh
curl -X PATCH "https://api.airtable.com/v0/{baseId}/{tableIdOrName}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "records": [
      {
        "id": "rec560UJdUtocSouk",
        "fields": {
          "Address": "501 Twin Peaks Blvd",
          "Name": "Twin Peaks",
          "Visited": true
        }
      },
      {
        "id": "rec3lbPRG4aVqkeOQ",
        "fields": {
          "Visited": true
        }
      }
    ]
  }'
```

### Example request (PATCH, upsert)

```sh
curl -X PATCH "https://api.airtable.com/v0/{baseId}/{tableIdOrName}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "performUpsert": {
      "fieldsToMergeOn": ["Name"]
    },
    "records": [
      {
        "fields": {
          "Address": "501 Twin Peaks Blvd",
          "Name": "Twin Peaks",
          "Visited": true
        }
      },
      {
        "fields": {
          "Name": "New Park",
          "Visited": true
        }
      }
    ]
  }'
```

### Example response (200, upsert)

```json
{
  "createdRecords": ["recsHMqsp3GEm3lEi"],
  "updatedRecords": ["rec560UJdUtocSouk"],
  "records": [
    {
      "createdTime": "2022-09-12T21:03:48.000Z",
      "fields": {
        "Address": "501 Twin Peaks Blvd",
        "Name": "Twin Peaks",
        "Visited": true
      },
      "id": "rec560UJdUtocSouk"
    },
    {
      "createdTime": "2022-11-15T01:02:04.400Z",
      "fields": {
        "Name": "New Park",
        "Visited": true
      },
      "id": "recsHMqsp3GEm3lEi"
    }
  ]
}
```

A non-upsert multiple update returns `{"records": [...]}` without the
`createdRecords`/`updatedRecords` arrays.
