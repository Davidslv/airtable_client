# Get record

> Source: https://airtable.com/developers/web/api/get-record
> Retrieved: 2026-07-18 (WebFetch)

## Endpoint

```
GET https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}
```

Retrieve a single record. Any "empty" fields (e.g. `""`, `[]`, or `false`) in the record
will not be returned.

## Path parameters

| Parameter | Type |
|---|---|
| `baseId` | string |
| `tableIdOrName` | string |
| `recordId` | string |

## Query parameters

| Parameter | Type | Description |
|---|---|---|
| `cellFormat` | `"json"` \| `"string"` | How cell values are formatted. `json`: field-type dependent JSON formatting. `string`: user-facing strings regardless of field type — requires `timeZone` and `userLocale`. Default: `json`. |
| `returnFieldsByFieldId` | boolean | When `true`, the `fields` object is keyed by field ID instead of field name. Default: `false`. |
| `includeDateDependencyMetadata` | boolean | When `true`, linked record cells are returned as objects with an `id` property; date-dependent linked records include a `dateDependencyMetadata` object. Default: `false`. |

## Example request

```sh
curl "https://api.airtable.com/v0/{baseId}/{tableIdOrName}/{recordId}" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Example response (200)

```json
{
  "createdTime": "2022-09-12T21:03:48.000Z",
  "fields": {
    "Address": "333 Post St",
    "Name": "Union Square",
    "Visited": true
  },
  "id": "rec560UJdUtocSouk"
}
```
