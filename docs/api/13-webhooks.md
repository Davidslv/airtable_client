# Airtable Web API — Webhooks

> Sources (retrieved 2026-07-18):
> - https://airtable.com/developers/web/api/webhooks-overview
> - https://airtable.com/developers/web/api/list-webhooks
> - https://airtable.com/developers/web/api/create-a-webhook
> - https://airtable.com/developers/web/api/delete-a-webhook
> - https://airtable.com/developers/web/api/list-webhook-payloads
> - https://airtable.com/developers/web/api/refresh-a-webhook
> - https://airtable.com/developers/web/api/enable-disable-webhook-notifications
> - https://airtable.com/developers/web/api/model/webhooks-specification
> - https://airtable.com/developers/web/api/model/webhooks-payload
> - https://airtable.com/developers/web/api/model/webhooks-table-changed

## Overview

"Webhooks are a user-configurable way to get programmatic notifications when data is
changed in an Airtable base."

The Webhooks API provides six operations:

- Create webhook
- Delete webhook
- List webhooks
- Enable/disable webhook notifications ("toggle notifications")
- List webhook payloads
- Refresh webhook

### Authentication

All requests require bearer token authentication in the `Authorization` header
(personal access tokens or OAuth tokens).

- `webhook:manage` scope is required for all webhook endpoints.
- Additional scopes depend on the subscribed `dataTypes`:
  - `data.records:read` for `tableData`
  - `schema.bases:read` for `tableFields` and `tableMetadata`

Constraint: "Client-side requests are not allowed because they would expose the
user's API token."

### Rate limiting

Webhook API requests are limited to **5 requests per second per base**. Exceeding
this returns a `429` status code; wait 30 seconds before retrying.

## Endpoints

### List webhooks

```
GET https://api.airtable.com/v0/bases/{baseId}/webhooks
```

- Auth: personal access token or OAuth integration
- Scope: `webhook:manage`
- User role: base read-only
- Billing plans: all

No request body.

Response schema:

```typescript
{
  webhooks: Array<{
    id: string
    areNotificationsEnabled: boolean
    cursorForNextPayload: number
    isHookEnabled: boolean
    lastSuccessfulNotificationTime: string | null
    notificationUrl: string | null
    expirationTime?: string
    lastNotificationResult?: {
      completionTimestamp: string
      durationMs: number
      retryNumber: number
      success: boolean
      error?: { message: string }
      willBeRetried?: boolean
    } | null
    specification: {
      options: {
        filters: {
          dataTypes: string[]
          recordChangeScope: string
        }
      }
    }
  }>
}
```

Example request:

```sh
curl "https://api.airtable.com/v0/bases/{baseId}/webhooks" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Example response:

```json
{
  "webhooks": [
    {
      "id": "ach00000000000000",
      "areNotificationsEnabled": true,
      "cursorForNextPayload": 1,
      "isHookEnabled": true,
      "lastSuccessfulNotificationTime": "2022-02-01T21:25:05.663Z",
      "notificationUrl": "https://foo.com/receive-ping",
      "expirationTime": "2023-01-20T00:00:00.000Z",
      "lastNotificationResult": {
        "completionTimestamp": "2022-02-01T21:25:05.663Z",
        "durationMs": 2.603,
        "retryNumber": 0,
        "success": true
      },
      "specification": {
        "options": {
          "filters": {
            "dataTypes": ["tableData"],
            "recordChangeScope": "tbltp8DGLhqbUmjK1"
          }
        }
      }
    }
  ]
}
```

### Create a webhook

```
POST https://api.airtable.com/v0/bases/{baseId}/webhooks
```

- Auth: personal access token or OAuth integration
- User role: base creator
- Scopes: `webhook:manage`, plus scopes determined by the subscribed data types
  (see Authentication above)
- Billing plans: all

Request body:

- `notificationUrl` (string, optional) — URL to receive notification pings
- `specification` (object, required) — describes the changes the webhook is
  interested in
  - `options` (object, required)
    - `filters` (object, required) — see Webhook specification below
    - `includes` (object, optional) — see Webhook specification below

Response:

- `id` (string) — webhook ID (`ach...`)
- `macSecretBase64` (string) — "The client should store this value to authenticate
  webhook pings" (only returned at creation time)
- `expirationTime` (string, ISO 8601, optional) — absent/null for webhooks created
  with legacy User API keys

Example request:

```sh
curl -X POST "https://api.airtable.com/v0/bases/{baseId}/webhooks" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "notificationUrl": "https://foo.com/receive-ping",
    "specification": {
      "options": {
        "filters": {
          "dataTypes": ["tableData"],
          "recordChangeScope": "tbltp8DGLhqbUmjK1"
        }
      }
    }
  }'
```

Example response:

```json
{
  "expirationTime": "2023-01-20T00:00:00.000Z",
  "id": "ach00000000000000",
  "macSecretBase64": "someBase64MacSecret"
}
```

### Delete a webhook

```
DELETE https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}
```

- Auth: personal access token or OAuth integration
- Scope: `webhook:manage`
- User role: base creator
- Billing plans: all

Path parameters: `baseId` (string), `webhookId` (string). Returns an (empty)
object.

### Enable/disable webhook notifications

```
POST https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/enableNotifications
```

- Auth: personal access token or OAuth integration
- Scope: `webhook:manage`
- User role: base creator
- Billing plans: all

Request body: `enable` (boolean, required). Returns an (empty) object.

```sh
curl -X POST "https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/enableNotifications" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{"enable": true}'
```

### List webhook payloads

```
GET https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/payloads
```

- Auth: personal access token or OAuth integration
- Scopes: depend on the subscribed `dataTypes` (see Authentication above)
- User role: base read-only
- Billing plans: all

Query parameters:

- `cursor` (number, optional) — "The first time this action is called, the cursor
  argument may be omitted from the request and will default to 1."
- `limit` (number, optional) — "A maximum of 50 payloads can be returned in a
  single request."

Response:

- `cursor` (number) — "The cursor field in the response indicates the transaction
  number of the payload that would immediately follow the last payload returned in
  this request."
- `mightHaveMore` (boolean) — "Indicates whether or not there are additional
  payloads."
- `payloads` (array of payload objects — see Payload format below)

Example request:

```sh
curl "https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/payloads" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

Example response:

```json
{
  "cursor": 5,
  "mightHaveMore": false,
  "payloads": [
    {
      "actionMetadata": {
        "source": "client",
        "sourceMetadata": {
          "user": {
            "email": "foo@bar.com",
            "id": "usr00000000000000",
            "permissionLevel": "create"
          }
        }
      },
      "baseTransactionNumber": 4,
      "payloadFormat": "v0",
      "timestamp": "2022-02-01T21:25:05.663Z"
    }
  ]
}
```

### Refresh a webhook

```
POST https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/refresh
```

- Auth: personal access token or OAuth integration
- Scope: `webhook:manage`
- User role: base creator
- Billing plans: all

No request body.

Response: `expirationTime` (string | null, required) — "The new time when the
webhook will expire and be disabled in the ISO format."

```sh
curl -X POST "https://api.airtable.com/v0/bases/{baseId}/webhooks/{webhookId}/refresh" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

```json
{ "expirationTime": "2023-01-30T00:00:00.000Z" }
```

## Webhook specification (filters and includes)

Source: https://airtable.com/developers/web/api/model/webhooks-specification

### `filters` object

- `dataTypes: array<"tableData" | "tableFields" | "tableMetadata">` — **required**.
  `"tableData"` covers record and cell value changes, `"tableFields"` covers field
  modifications, `"tableMetadata"` covers table name/description updates.
- `recordChangeScope: string` — optional. Restricts payloads to a specific
  TableId or ViewId. Form view and List view are currently unsupported as scopes.
- `changeTypes: array<"add" | "remove" | "update">` — optional. Limits payloads to
  particular modification categories.
- `fromSources: array<"client" | "publicApi" | "formSubmission" | "formPageSubmission" | "automation" | "system" | "sync" | "anonymousUser" | "unknown">`
  — optional. Filters by change origin; defaults to all sources when omitted.
- `sourceOptions: object` — optional. Nested filtering for form views and
  interface pages via `formSubmission.viewId` or `formPageSubmission.pageId`.
- `watchDataInFieldIds: array<string>` — optional. Only generate payloads for
  value changes in these fields; when omitted, all fields are watched. The webhook
  enters an error state if a watched field is deleted.
- `watchSchemasOfFieldIds: array<string>` — optional. Only generate payloads for
  schema changes of these fields; defaults to all fields when omitted. The webhook
  enters an error state if a watched field is deleted.

### `includes` object

- `includeCellValuesInFieldIds: array<string> | "all"` — optional. Fields whose
  cell values appear in payloads regardless of whether they changed.
- `includePreviousCellValues: boolean` — optional. When enabled, payloads contain
  prior cell values.
- `includePreviousFieldDefinitions: boolean` — optional. When enabled, payloads
  contain prior field definitions.

## Notification delivery

When matching changes occur, Airtable sends a POST request to the webhook's
`notificationUrl` with a small ping body:

```json
{
  "base": { "id": "app00000000000000" },
  "webhook": { "id": "ach00000000000000" },
  "timestamp": "2022-02-01T21:25:05.663Z"
}
```

The receiver must respond with HTTP `200` or `204` and an empty body, then
separately fetch the actual change payloads via **list webhook payloads**.

### Delivery guarantees and retries

- "Notification pings are at-least-once" — duplicates are possible. Use
  `baseTransactionNumber` (transaction numbers) to detect already-processed
  payloads.
- On failure, Airtable "retries the ping up to 13 times with exponential backoff
  time starting at 10 seconds", i.e. retries continue "for approximately one day".
- After 13 failed attempts, "we drop the ping and disable notifications for the
  webhook". Recovery requires calling the enable/disable webhook notifications
  endpoint (`enable: true`) to resume receiving pings.

## MAC signature verification

Each notification ping carries an `X-Airtable-Content-MAC` header containing an
HMAC-SHA256 of the request body, computed with the webhook's MAC secret
(`macSecretBase64` from the create response). Reference implementation from the
official docs (JavaScript):

```js
const macSecretDecoded = Buffer.from(macSecretBase64FromCreate, 'base64');
const body = Buffer.from(JSON.stringify(webhookNotificationDeliveryPayload), 'utf8');
const hmac = require('crypto').createHmac('sha256', macSecretDecoded);
hmac.update(body.toString(), 'ascii');
const expectedContentHmac = 'hmac-sha256=' + hmac.digest('hex');
```

Compare `expectedContentHmac` with the `X-Airtable-Content-MAC` header value.

Ruby equivalent (derived from the above; not from the Airtable docs):

```ruby
require "openssl"
require "base64"

secret   = Base64.decode64(mac_secret_base64)
digest   = OpenSSL::HMAC.hexdigest("SHA256", secret, request_body)
expected = "hmac-sha256=#{digest}"
# secure-compare `expected` against the X-Airtable-Content-MAC header
```

## Expiration and refresh

- Webhooks created with personal access tokens or OAuth tokens expire after
  **7 days**.
- Calling **refresh a webhook** or **list webhook payloads** extends the life to
  7 days from the refresh time.
- After expiration, the webhook's metadata and payloads remain retrievable for
  7 additional days.
- Webhooks created with legacy User API keys do not expire (Enterprise-only; such
  webhooks can no longer be created).

## Payload format

Source: https://airtable.com/developers/web/api/model/webhooks-payload

Each payload object (payload format `"v0"`) has:

Required fields (all variants):

- `timestamp: string` — "The time the action occurred"
- `baseTransactionNumber: number` — "A number which can be used to determine all
  changes within a transaction"
- `payloadFormat: "v0"` — "The payload format's version number"
- `actionMetadata` — details of the triggering action: `source` (one of the
  `fromSources` values above) and `sourceMetadata` (e.g. the acting `user` with
  `id`, `email`, `permissionLevel`)

Optional fields:

- `changedTablesById: object` — modified tables, keyed by table ID (see
  table-changed structure below)
- `createdTablesById: object` — new tables, keyed by table ID
- `destroyedTableIds: array<string>` — deleted table IDs

Error payloads additionally carry:

- `error: true` (required indicator)
- `code: "INVALID_FILTERS" | "INVALID_HOOK" | "INTERNAL_ERROR"`

Forward-compatibility notes from the docs: clients must not assume optional fields
are present; new fields may be added without notice, "but existing keys won't be
changed or removed without notice."

### Table-changed structure (`changedTablesById[tableId]`)

Source: https://airtable.com/developers/web/api/model/webhooks-table-changed

"Previous and unchanged values are only a part of the payload if the specification
contains them in the includes object." Which of the created/changed/destroyed
sub-objects appear depends on the specification filters and the actual changes.

- `changedMetadata` (optional) — table-level changes:
  - `current`: present `name` and `description`
  - `previous`: former `name` and `description`
- `createdFieldsById` (optional) — new fields keyed by field ID, each with
  `type` (Field type, required) and `name` (required)
- `changedFieldsById` (optional) — modified fields keyed by field ID:
  - `current`: updated `type` and/or `name`
  - `previous`: former `type` and/or `name`
- `destroyedFieldIds` (optional) — array of deleted field IDs
- `createdRecordsById` (optional) — new records keyed by record ID, each with
  `cellValuesByFieldId` and `createdTime`
- `changedRecordsById` (optional) — modified records keyed by record ID:
  - `current`: new cell values (`cellValuesByFieldId`)
  - `previous`: former cell values (only with `includePreviousCellValues`)
  - `unchanged`: unmodified cell values (only if requested via the specification's
    `includes`)
- `destroyedRecordIds` (optional) — array of deleted record IDs
- `changedViewsById` (optional) — "This is only included when recordChangeScope is
  a view id." Contains view-scoped `createdRecordsById`, `changedRecordsById`, and
  `destroyedRecordIds`.
