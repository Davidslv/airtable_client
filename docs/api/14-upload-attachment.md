# Airtable Web API — Upload attachment

> Source (retrieved 2026-07-18):
> - https://airtable.com/developers/web/api/upload-attachment

## Endpoint

```
POST https://content.airtable.com/v0/{baseId}/{recordId}/{attachmentFieldIdOrName}/uploadAttachment
```

Note on the host: this endpoint is served from the **content** domain
(`content.airtable.com`), not the standard `api.airtable.com` host used by the
rest of the Web API. (The underlying OpenAPI spec marks the operation with
`"x-airtable-is-content-domain": true`.)

## Description

"Upload an attachment up to 5 MB to an attachment cell via the file bytes
directly."

"To upload attachments above this size that are accessible by a public URL, they
can be added using
https://airtable.com/developers/web/api/field-model#multipleattachment" (i.e. by
writing a `url` into a multipleAttachments field via a normal record update).

## Requirements

- Authentication: personal access token or OAuth integration
- Scope: `data.records:write`
- User role: base editor
- Billing plans: all

## Path parameters

| Parameter | Type | Pattern |
|---|---|---|
| `baseId` | string | `app[0-9a-zA-Z]{14}$` |
| `recordId` | string | `rec[0-9a-zA-Z]{14}$` |
| `attachmentFieldIdOrName` | string | `[^/]+$` (field ID or field name) |

## Request body (`application/json`)

- `contentType` (string, required) — content type, e.g. `"image/jpeg"`
- `file` (string, required) — the file content, Base64-encoded
- `filename` (string, required) — file name including extension, e.g. `"foo.jpg"`

## Response (200)

- `id` (string, required) — record ID
- `createdTime` (string, required) — ISO 8601 timestamp
- `fields` (object, required) — cell values keyed by **field ID**; the attachment
  field's value is an array of attachment objects (`id`, `filename`, `size`,
  `type`, `url`). See the Cell Values / field model documentation
  (https://airtable.com/developers/web/api/field-model) for cell value response
  types.

## Example

Request ("Upload a text file to an attachment field"):

```sh
curl -X POST "https://content.airtable.com/v0/{baseId}/{recordId}/{attachmentFieldIdOrName}/uploadAttachment" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "contentType": "text/plain",
    "file": "SGVsbG8gd29ybGQ=",
    "filename": "sample.txt"
  }'
```

Response:

```json
{
  "id": "rec00000000000000",
  "createdTime": "2022-02-01T21:25:05.663Z",
  "fields": {
    "fld00000000000000": [
      {
        "filename": "sample.txt",
        "id": "att00000000000000",
        "size": 11,
        "type": "text/plain",
        "url": "https://v5.airtableusercontent.com/..."
      }
    ]
  }
}
```
