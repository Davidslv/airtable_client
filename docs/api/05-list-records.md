# List records

> Source: https://airtable.com/developers/web/api/list-records
> Retrieved: 2026-07-18 (WebFetch + raw HTML verification of the page's embedded OpenAPI schema)

## Endpoint

```
GET https://api.airtable.com/v0/{baseId}/{tableIdOrName}
```

List records in a table. Table names and table IDs can be used interchangeably; Airtable
recommends using table IDs so requests do not break when a table is renamed.

Authentication: personal access token or OAuth token with scope `data.records:read`.
User role: base read-only or above (all billing plans).

### URL-length limit and the POST variant

From the page (verbatim):

> **Note** Airtable's API only accepts request with a URL shorter than 16,000 characters.
> Encoded formulas may cause your requests to exceed this limit. To fix this issue you can
> instead make a POST request to `/v0/{baseId}/{tableIdOrName}/listRecords` while passing
> the parameters within the body of the request instead of the query parameters.

## Pagination

From the page (verbatim):

> The server returns one page of records at a time. Each page will contain **pageSize**
> records, which is 100 by default. If there are more records, the response will contain
> an **offset**. To fetch the next page of records, include **offset** in the next
> request's parameters. Pagination will stop when you've reached the end of your table.
> If the **maxRecords** parameter is passed, pagination will stop once you've reached
> this maximum.
>
> Returned records do not include any fields with "empty" values, e.g. `""`, `[]`, or `false`.

Query parameters must be URL encoded (helper libraries such as Airtable.js encode them
automatically).

## Query parameters

| Parameter | Type | Description (from the page's schema) |
|---|---|---|
| `timeZone` | Timezone | The time zone that should be used to format dates when using `string` as the `cellFormat`. Required when using `string` as the `cellFormat`. |
| `userLocale` | string | The user locale that should be used to format dates when using `string` as the `cellFormat`. Required when using `string` as the `cellFormat`. |
| `pageSize` | number | The number of records returned in each request. Must be less than or equal to 100. Default is 100. |
| `maxRecords` | number | The maximum total number of records that will be returned in your requests. If this value is larger than `pageSize` (which is 100 by default), you may have to load multiple pages to reach this total. |
| `offset` | string | To fetch the next page of records, include offset from the previous request in the next request's parameters. |
| `view` | string | The name or ID of a view in the table. If set, only the records in that view will be returned. The records will be sorted according to the order of the view unless the `sort` parameter is included, which overrides that order. Fields hidden in this view will be returned in the results. To only return a subset of fields, use the `fields` parameter. |
| `sort` | array of objects | A list of sort objects that specifies how the records will be ordered. Each sort object must have a `field` key specifying the name of the field to sort on, and an optional `direction` key that is either `"asc"` or `"desc"`. The default direction is `"asc"`. The `sort` parameter overrides the sorting of the view specified in the `view` parameter. If neither the `sort` nor the `view` parameter is included, the order of records is arbitrary. |
| `filterByFormula` | string | A formula used to filter records. The formula will be evaluated for each record, and if the result is not `0`, `false`, `""`, `NaN`, `[]`, or `#Error!` the record will be included in the response. If combined with the `view` parameter, only records in that view which satisfy the formula will be returned. The formula must be URL encoded first. Formulas can use field names or field IDs inside the formula. (URL > 16,000 chars: use the POST `listRecords` variant.) |
| `cellFormat` | `"json"` \| `"string"` | The format that should be used for cell values. `json`: cells will be formatted as JSON, depending on the field type. `string`: cells will be formatted as user-facing strings, regardless of the field type; `timeZone` and `userLocale` are required when using `string`. You should not rely on the format of these strings, as it is subject to change. The default is `json`. |
| `fields` | array of strings | Only data for fields whose names or IDs are in this list will be included in the result. If you don't need every field, you can use this parameter to reduce the amount of data transferred. |
| `returnFieldsByFieldId` | boolean | An optional boolean value that lets you return field objects where the key is the field id. This defaults to `false`, which returns field objects where the key is the field name. |
| `recordMetadata` | array of strings | An optional field that, if specified, includes `commentCount` on each record returned. (Only allowed value: `"commentCount"`.) |
| `includeDateDependencyMetadata` | boolean | An optional boolean value that returns linked record cell values as objects instead of record IDs. When `true`, all linked record fields return an array of objects with an `id` property; linked record fields configured for date dependencies include an optional `dateDependencyMetadata` object with `dependencyType` and `buffer` fields (when date dependencies are configured in fixed mode). When `false` or unset, linked record fields return an array of record ID strings. Defaults to `false`. |

## Example request

```sh
curl "https://api.airtable.com/v0/{baseId}/{tableIdOrName}" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## Example response (200)

```json
{
  "records": [
    {
      "id": "rec560UJdUtocSouk",
      "createdTime": "2022-09-12T21:03:48.000Z",
      "fields": {
        "Name": "Union Square",
        "Address": "333 Post St",
        "Visited": true
      }
    },
    {
      "id": "rec3lbPRG4aVqkeOQ",
      "createdTime": "2022-09-12T21:03:48.000Z",
      "fields": {
        "Name": "Ferry Building",
        "Address": "1 Ferry Building"
      }
    }
  ]
}
```

When more pages exist the response also contains a top-level `"offset"` string to pass
into the next request.

## Documented errors (from the page's schema examples)

- Invalid `filterByFormula`: `{"error": {"message": "Maximum filter count per parameter is 100", "type": "TOO_MANY_FILTERS"}}` (one example among formula errors)
- Invalid `pageSize`: error message beginning "Maximum pageSiz…" (truncated in retrieved source; the constraint is pageSize <= 100 per the parameter description above)
