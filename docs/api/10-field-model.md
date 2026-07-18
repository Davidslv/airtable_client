# Airtable Web API — Field model (field types and cell values)

> **Source:** https://airtable.com/developers/web/api/field-model
> **Retrieved:** 2026-07-18
>
> Extracted from the official page's embedded OpenAPI specification
> (`window.initData.openApi['x-airtable-fieldInfo'].publicColumnTypeSchemas`) plus the
> rendered page text for section labels and prose. Not hand-written from memory.
>
> Note: `https://airtable.com/developers/web/api/model/cell-values` does **not** exist as a
> separate page — it redirects to the API reference index; the field/cell-value model is
> documented on the field-model page only (checked 2026-07-18).

This documents all of the currently supported field types and their corresponding cell value
formats, as well as their option formats.

**Note:** Webhooks have different cell payloads for some cell types (e.g. single select).
Those are the "Cell format V2 (webhooks)" sections below.

**Warning (from Airtable):** More field types may be added in the future and this will not be
considered a breaking change. API consumers are expected to handle unknown field types
gracefully. Object definitions are not meant to exhaustively describe the shape; new properties
can be added and will not be considered a breaking change.

Reading legend: properties are required unless marked *(optional)*. `"x" | "y"` is an enum of
literal values. "Cell format" without a read/write qualifier means the same format is used for
both reading and writing. Where a cell format or options block is shown as a bulleted property
list, the value is a JSON object with those properties.

## Summary

| Field | API `type` | Cell value writable? |
|---|---|---|
| AI Text | `aiText` | No (computed) |
| Attachment | `multipleAttachments` | Yes (write format differs from read) |
| Auto number | `autoNumber` | No (computed) |
| Barcode | `barcode` | Yes (same format for read and write) |
| Button | `button` | No (computed) |
| Checkbox | `checkbox` | Yes (same format for read and write) |
| Collaborator | `singleCollaborator` | Yes (write format differs from read) |
| Count | `count` | No (computed) |
| Created by | `createdBy` | No (computed) |
| Created time | `createdTime` | No (computed) |
| Currency | `currency` | Yes (same format for read and write) |
| Date | `date` | Yes (same format for read and write) |
| Date and time | `dateTime` | Yes (same format for read and write) |
| Duration | `duration` | Yes (same format for read and write) |
| Email | `email` | Yes (same format for read and write) |
| Formula | `formula` | No (computed) |
| Last modified by | `lastModifiedBy` | No (computed) |
| Last modified time | `lastModifiedTime` | No (computed) |
| Link to another record | `multipleRecordLinks` | Yes (write format differs from read) |
| Long text | `multilineText` | Yes (same format for read and write) |
| Lookup | `multipleLookupValues` | No (computed) |
| Multiple collaborator | `multipleCollaborators` | Yes (write format differs from read) |
| Multiple select | `multipleSelects` | Yes (same format for read and write) |
| Number | `number` | Yes (same format for read and write) |
| Percent | `percent` | Yes (same format for read and write) |
| Phone | `phoneNumber` | Yes (same format for read and write) |
| Rating | `rating` | Yes (same format for read and write) |
| Rich text | `richText` | Yes (same format for read and write) |
| Rollup | `rollup` | No (computed) |
| Single line text | `singleLineText` | Yes (same format for read and write) |
| Single select | `singleSelect` | Yes (same format for read and write) |
| Sync source | `externalSyncSource` | No (computed) |
| Url | `url` | Yes (same format for read and write) |

## AI Text (`aiText`)

Long text (with AI output enabled)

AI generated text can depend on other cells in the same record and can be in a loading state.

### Cell format (read only)

- **any of the following**
  - **Option 1:** object
    - `isStale`: `boolean` — If the cell should be recomputed due to a dependency change. This can either be a dependent field or the field configuration.
    - `state`: `"empty" | "loading" | "generated"` — The current state of the cell.
    - `value`: `string | null` — The value that is shown to the user inside of the cell
  - **Option 2:** object
    - `errorType`: `string` — A short string that describes the error.
    - `isStale`: `boolean` — If the cell should be recomputed due to a dependency change. This can either be a dependent field or the field configuration.
    - `state`: `"error"` — Whether the cell is currently in an error state.
    - `value`: `string | null` — The value that is shown to the user inside of the cell

### Field type and options (read only)

- `options`: `object`
  - `prompt` *(optional)*: `array` — each element is **any of the following** — The prompt that is used to generate the results in the AI field, additional object types may be added in the future. Currently, this is an array of strings or objects that identify any fields interpolated into the prompt. The prompt will not currently be provided if this field config is within another fields configuration (like a lookup field)
    - **Option 1:** string
    - **Option 2:** object
      - `field`: `object`
        - `fieldId`: `string`
  - `referencedFieldIds` *(optional)*: `array of string` — The other fields in the record that are used in the ai field The referencedFieldIds will not currently be provided if this field config is within another fields configuration (like a lookup field)
- `type`: `"aiText"`

## Attachment (`multipleAttachments`)

Attachments allow you to add images, documents, or other files which can then be viewed or downloaded.

URLs returned will expire 2 hours after being returned from our API. If you want to persist the attachments, we recommend downloading them instead of saving the URL. See our [support article](https://support.airtable.com/docs/changes-to-airtable-attachments) for more information.

### Cell format (read)

- `array of objects`
  - `filename`: `string` — Filename, e.g. "foo.jpg"
  - `height`: `number` — Height, in pixels (these may be available if the attachment is an image)
  - `id`: `string` — Unique attachment id
  - `size`: `number` — File size, in bytes
  - `thumbnails`: `object` — These small, large, and full thumbnails may be available if attachment is an image or document
    - `full` *(optional)*: `object`
      - `height`: `number`
      - `url`: `string` — These may be available if the attachment is an image or document. See notes under `url` about the lifetime of these URLs.
      - `width`: `number`
    - `large` *(optional)*: `object`
      - `height`: `number`
      - `url`: `string` — These may be available if the attachment is an image or document. See notes under `url` about the lifetime of these URLs.
      - `width`: `number`
    - `small` *(optional)*: `object`
      - `height`: `number`
      - `url`: `string` — These may be available if the attachment is an image or document. See notes under `url` about the lifetime of these URLs.
      - `width`: `number`
  - `type`: `string` — Content type, e.g. "image/jpeg"
  - `url`: `string` — url, e.g. "https://v5.airtableusercontent.com/foo". URLs returned will expire 2 hours after being returned from our API. If you want to persist the attachments, we recommend downloading them instead of saving the URL. See [our support article](https://support.airtable.com/docs/airtable-attachment-url-behavior) for more information.
  - `width`: `number` — Width, in pixels (these may be available if the attachment is an image)

### Cell format (write)

- `array` — each element is **any of the following**
  - **Option 1:** object — To create new attachments, provide the url and optionally filename. You must also provide the id's for any existing attachment objects you wish to keep. Note that in most cases the API does not currently return an error code for failed attachment object creation given attachment uploading happens in an asynchronous manner, such cases will manifest with the attachment object either being cleared from the cell or persisted with generated URLs that return error responses when queried. If the same attachment URL fails to upload multiple times in a short time interval then the API may return an ATTACHMENTS_FAILED_UPLOADING error code in the details field of the response and the attachment object will be cleared from the cell synchronously. We also require URLs used to upload have the https:// or http:// protocol (Note: http:// support will be removed in the near future), have a limit of 3 max redirects, and a file size limit of 1GB. In addition, URLs must be publicly accessible, in cases where cookie authentication or logging in to access the file is required, the login page HTML will be downloaded instead of the file.
    - `filename` *(optional)*: `string` — Filename, e.g. "foo.jpg"
    - `url`: `string` — url, e.g. "https://v5.airtableusercontent.com/foo". URLs returned will expire 2 hours after being returned from our API. If you want to persist the attachments, we recommend downloading them instead of saving the URL. See [our support article](https://support.airtable.com/docs/airtable-attachment-url-behavior) for more information.
  - **Option 2:** object
    - `id`: `string` — When writing an attachment object, be sure to include all existing attachment objects by providing an `id`. This can be retrieved using the [get record endpoint](/api/get-record). To remove attachments, include the existing array of attachment objects, excluding any that you wish to remove.

### Field type and options (read)

- `options`: `object`
  - `isReversed`: `boolean` — Whether attachments are rendered in the reverse order from the cell value in the Airtable UI (i.e. most recent first). You generally do not need to rely on this option.
- `type`: `"multipleAttachments"`

### Field type and options (write)

- `type`: `"multipleAttachments"`

## Auto number (`autoNumber`)

Automatically incremented unique counter for each record.

### Cell format (read only)

`number`

### Field type and options (read only)

- `type`: `"autoNumber"`

## Barcode (`barcode`)

Use the Airtable iOS or Android app to scan barcodes.

### Cell format

The barcode object may contain the following two properties, both of which are optional.

- `text`: `string` — Barcode data
- `type` *(optional)*: `string | null` — Barcode symbology, e.g. "upce" or "code39"

### Field type and options

- `type`: `"barcode"`

## Button (`button`)

A button that can be clicked from the Airtable UI to open a URL or open an extension.

### Cell format (read only)

Object providing details about the button configuration.

- `label`: `string` — Button label
- `url`: `string | null` — For "Open URL" actions, the computed url value

### Field type and options (read only)

- `type`: `"button"`

## Checkbox (`checkbox`)

### Cell format

`true` — This field is "true" when checked and otherwise empty. You can write to the cell with "false", but the read value will be still be "empty" (unchecked).

### Field type and options

Bases on a free or plus plan are limited to using the `'check'` icon and `'greenBright'` color.

- `options`: `object`
  - `color`: `"greenBright" | "tealBright" | "cyanBright" | "blueBright" | "purpleBright" | "pinkBright" | "redBright" | "orangeBright" | "yellowBright" | "grayBright"` — The color of the checkbox.
  - `icon`: `"check" | "xCheckbox" | "star" | "heart" | "thumbsUp" | "flag" | "dot"` — The icon name of the checkbox.
- `type`: `"checkbox"`

## Collaborator (`singleCollaborator`)

A collaborator field lets you add collaborators to your records. Collaborators can optionally be notified when they're added (using the field settings in the UI). A single collaborator field has been configured to only reference one user collaborator.

### Cell format (read)

Object providing details about the user collaborator in this field.

- `email` *(optional)*: `string` — User's email address
- `id`: `string` — User id or group id
- `name` *(optional)*: `string` — User's display name (may be omitted if the user hasn't created an account)
- `permissionLevel` *(optional)*: `"none" | "read" | "comment" | "edit" | "create"` — User's collaborator permission Level This is only included if you're observing a webhooks response.
- `profilePicUrl` *(optional)*: `string` — User's profile picture This is only included if it exists for the user **and** you're observing a webhooks response.

### Cell format (write)

- **any of the following**
  - **Option 1:** object
    - `id`: `string` — The user id, group id of the user
  - **Option 2:** object
    - `email`: `string` — The user's email address

### Field type and options

- `options` *(optional)*: `object`
- `type`: `"singleCollaborator"`

## Count (`count`)

Number of linked records, from a linked record field in the same table.

### Cell format (read only)

`number`

### Field type and options (read only)

- `options`: `object`
  - `isValid`: `boolean` — `false` when recordLinkFieldId is null, e.g. the referenced column was deleted.
  - `recordLinkFieldId` *(optional)*: `string | null`
- `type`: `"count"`

## Created by (`createdBy`)

The collaborator who created the record.

### Cell format (read only)

Object providing details about the user collaborator in this field.

- `email` *(optional)*: `string` — User's email address
- `id`: `string` — User id or group id
- `name` *(optional)*: `string` — User's display name (may be omitted if the user hasn't created an account)
- `permissionLevel` *(optional)*: `"none" | "read" | "comment" | "edit" | "create"` — User's collaborator permission Level This is only included if you're observing a webhooks response.
- `profilePicUrl` *(optional)*: `string` — User's profile picture This is only included if it exists for the user **and** you're observing a webhooks response.

### Field type and options (read only)

- `type`: `"createdBy"`

## Created time (`createdTime`)

The time the record was created in UTC e.g. "2022-08-29T07:00:00.000Z" or "2022-08-29"

### Cell format (read only)

`string`

### Field type and options (read only)

- `options`: `object`
  - `result` *(optional)*: **any of the following** — This will always be a `date` or `dateTime` field config.
    - **Option 1:** object
      - `options`: `object`
        - `dateFormat`: `object`
          - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
          - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
      - `type`: `"date"`
    - **Option 2:** object
      - `options`: `object`
        - `dateFormat`: `object`
          - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
          - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
        - `timeFormat`: `object`
          - `format`: `"h:mma" | "HH:mm"`
          - `name`: `"12hour" | "24hour"`
        - `timeZone`: `Timezone`
      - `type`: `"dateTime"`
- `type`: `"createdTime"`

## Currency (`currency`)

Currency value. Symbol set with the field config.

### Cell format

`number`

### Field type and options

- `options`: `object`
  - `precision`: `number` — Indicates the number of digits shown to the right of the decimal point for this field. (0-7 inclusive)
  - `symbol`: `string` — Currency symbol to use.
- `type`: `"currency"`

## Date (`date`)

String (ISO 8601 formatted date)

UTC date, e.g. "2022-09-05".

### Cell format

`string` — A date. When reading from and writing to a date field, the cell value will always be an [ISO 8601](https://www.iso.org/iso-8601-date-and-time-format.html) formatted date. (Field options specify how it's formatted in the main Airtable UI - format can be used with [moment.js](https://momentjs.com/) to match that.) The date format string follows the moment.js structure documented [here](https://momentjs.com/docs/#/parsing/string-format/). When using the Airtable.js library you can also use a [Date object](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Date).

### Field type and options (read)

- `options`: `object`
  - `dateFormat`: `object`
    - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
    - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
- `type`: `"date"`

### Field type and options (write)

- `options`: `object`
  - `dateFormat`: `object`
    - `format` *(optional)*: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — Format is optional when writing, but it must match the corresponding name if provided. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
    - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
- `type`: `"date"`

## Date and time (`dateTime`)

String (ISO 8601 formatted date)

UTC date and time, e.g. "2022-09-05T07:00:00.000Z".

### Cell format

`string` — A date and time. When reading from and writing to a date field, the cell value will always be an [ISO 8601](https://www.iso.org/iso-8601-date-and-time-format.html) formatted date. (Field options specify how it's formatted in the main Airtable UI - format can be used with [moment.js](https://momentjs.com/) to match that.) When using the Airtable.js library you can also use a [Date object](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Date). When writing to a `dateTime` field configured with a non `utc` or `client` time zone like `America/Los_Angeles`, ambiguous string inputs like "2020-09-05T07:00:00" and "2020-09-08" will be interpreted according to the `timeZone` of the field instead of `utc`, and nonambiguous string inputs with zone offset like "2020-09-05T07:00:00.000Z" and "2020-09-08T00:00:00-07:00" will be interpreted correctly as the underlying timestamp.

### Field type and options (read)

- `options`: `object`
  - `dateFormat`: `object`
    - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
    - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
  - `timeFormat`: `object`
    - `format`: `"h:mma" | "HH:mm"`
    - `name`: `"12hour" | "24hour"`
  - `timeZone`: `Timezone`
- `type`: `"dateTime"`

### Field type and options (write)

- `options`: `object`
  - `dateFormat`: `object`
    - `format` *(optional)*: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — Format is optional when writing, but it must match the corresponding name if provided. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
    - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
  - `timeFormat`: `object`
    - `format` *(optional)*: `"h:mma" | "HH:mm"`
    - `name`: `"12hour" | "24hour"`
  - `timeZone`: `Timezone`
- `type`: `"dateTime"`

## Duration (`duration`)

An integer representing number of seconds.

### Cell format

`number`

### Field type and options

- `options`: `object`
  - `durationFormat`: `"h:mm" | "h:mm:ss" | "h:mm:ss.S" | "h:mm:ss.SS" | "h:mm:ss.SSS"`
- `type`: `"duration"`

## Email (`email`)

A valid email address.

### Cell format

`string`

### Field type and options

- `type`: `"email"`

## Formula (`formula`)

Compute a value in each record based on other fields in the same record.

### Cell format (read only)

`string | number | true | array of (string | number)` — Computed value - Check options.result to know the resulting field type.

### Field type and options (read only)

- `options`: `object`
  - `formula`: `string` — The formula including fields referenced by their IDs. For example, LEFT(4, {Birthday}) in the Airtable.com formula editor will be returned as LEFT(4, {fldXXXXXXXXXXXXXX}) via API.
  - `isValid`: `boolean` — `false` if the formula contains an error.
  - `referencedFieldIds`: `array of string | null` — All fields in the record that are used in the formula.
  - `result`: `Field type and options | null` — The resulting field type and options returned by the formula. See other field type configs on this page for the possible values. Can be null if invalid.
- `type`: `"formula"`

## Last modified by (`lastModifiedBy`)

Shows the collaborator who most recently modified any editable field or just in specific editable fields.

### Cell format (read only)

Object providing details about the user collaborator in this field.

- `email` *(optional)*: `string` — User's email address
- `id`: `string` — User id or group id
- `name` *(optional)*: `string` — User's display name (may be omitted if the user hasn't created an account)
- `permissionLevel` *(optional)*: `"none" | "read" | "comment" | "edit" | "create"` — User's collaborator permission Level This is only included if you're observing a webhooks response.
- `profilePicUrl` *(optional)*: `string` — User's profile picture This is only included if it exists for the user **and** you're observing a webhooks response.

### Field type and options (read only)

- `type`: `"lastModifiedBy"`

## Last modified time (`lastModifiedTime`)

The time the record was last modified in UTC e.g. "2022-08-29T07:00:00.000Z" or "2022-08-29"

### Cell format (read only)

`string`

### Field type and options (read only)

- `options`: `object`
  - `isValid`: `boolean` — False if this formula/field configuation has an error
  - `referencedFieldIds`: `array of string | null` — The fields to check the last modified time of
  - `result`: **any of the following** — This will always be a `date` or `dateTime` field config.
    - **Option 1:** object
      - `options`: `object`
        - `dateFormat`: `object`
          - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
          - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
      - `type`: `"date"`
    - **Option 2:** object
      - `options`: `object`
        - `dateFormat`: `object`
          - `format`: `"l" | "LL" | "M/D/YYYY" | "D/M/YYYY" | "YYYY-MM-DD"` — `format` is always provided when reading. (`l` for local, `LL` for friendly, `M/D/YYYY` for us, `D/M/YYYY` for european, `YYYY-MM-DD` for iso)
          - `name`: `"local" | "friendly" | "us" | "european" | "iso"`
        - `timeFormat`: `object`
          - `format`: `"h:mma" | "HH:mm"`
          - `name`: `"12hour" | "24hour"`
        - `timeZone`: `Timezone`
      - `type`: `"dateTime"`
    - **Option 3:** `null`
- `type`: `"lastModifiedTime"`

## Link to another record (`multipleRecordLinks`)

### Cell format V1 (read)

Array of either linked record IDs or objects with `id` and optional `dateDependencyMetadata`. Most APIs will return record IDs by default; some accept an `includeDateDependencyMetadata` query parameter to return the second format including date dependency information.

- **any of the following**
  - **Option 1:** `array of string` — Record ID
  - **Option 2:** array of objects
    - `dateDependencyMetadata` *(optional)*: `Date Dependency Metadata` — Date dependency metadata. Only present when the field is configured as the predecessor field and date dependencies rescheduling mode is set to 'fixed'.
    - `id`: `string` — Record ID

### Cell format V1 (write)

`array of string` — Array of linked records IDs from the linked table.

### Cell format V2 (webhooks)

- `array of objects`
  - `id`: `string` — Record ID
  - `name`: `string`

### Field type and options (read)

- `options`: `object`
  - `inverseLinkFieldId` *(optional)*: `string` — The ID of the field in the linked table that links back to this one
  - `isReversed`: `boolean` — Whether linked records are rendered in the reverse order from the cell value in the Airtable UI (i.e. most recent first). You generally do not need to rely on this option.
  - `linkedTableId`: `string` — The ID of the table this field links to
  - `prefersSingleRecordLink`: `boolean` — Whether this field prefers to only have a single linked record. While this preference is enforced in the Airtable UI, it is possible for a field that prefers single linked records to have multiple record links (for example, via copy-and-paste or programmatic updates).
  - `viewIdForRecordSelection` *(optional)*: `string` — The ID of the view in the linked table to use when showing a list of records to select from.
- `type`: `"multipleRecordLinks"`

### Field type and options (write)

Creating "multipleRecordLinks" fields is supported but updating options for existing "multipleRecordLinks" fields is not supported.

- `options`: `object`
  - `linkedTableId`: `string` — The ID of the table this field links to
  - `viewIdForRecordSelection` *(optional)*: `string` — The ID of the view in the linked table to use when showing a list of records to select from
- `type`: `"multipleRecordLinks"`

## Long text (`multilineText`)

### Cell format

`string` — Multiple lines of text, which may contain "mention tokens", e.g. `<airtable:mention id="menE1i9oBaGX3DseR">@Alex</airtable:mention>`

### Field type and options

- `type`: `"multilineText"`

## Lookup (`multipleLookupValues`)

Lookup a field on linked records.

### Cell format V1 (read only)

`array of (number | string | boolean | any)` — Array of cell values from a field in the linked table.

### Cell format V2 (webhooks)

- `linkedRecordIds`: `array of string`
- `valuesByLinkedRecordId`: `object (map of Record ID -> array of any)`

### Field type and options (read only)

- `options`: `object`
  - `fieldIdInLinkedTable`: `string | null` — The field in the linked table that this field is looking up.
  - `isValid`: `boolean` — Is the field currently valid (e.g. false if the linked record field has been deleted)
  - `recordLinkFieldId`: `string | null` — The linked record field in the current table.
  - `result`: `Field type and options | null` — The field type and options inside of the linked table. See other field type configs on this page for the possible values. Can be null if invalid.
- `type`: `"multipleLookupValues"`

## Multiple collaborator (`multipleCollaborators`)

Array of objects providing details about the user or [user group](https://support.airtable.com/docs/user-groups) collaborators in this field.

Note: Adding user groups to multiple collaborator fields is an enterprise feature.

### Cell format (read)

- `array of objects` — Object providing details about the user collaborator in this field.
  - `email` *(optional)*: `string` — User's email address
  - `id`: `string` — User id or group id
  - `name` *(optional)*: `string` — User's display name (may be omitted if the user hasn't created an account)
  - `permissionLevel` *(optional)*: `"none" | "read" | "comment" | "edit" | "create"` — User's collaborator permission Level This is only included if you're observing a webhooks response.
  - `profilePicUrl` *(optional)*: `string` — User's profile picture This is only included if it exists for the user **and** you're observing a webhooks response.

### Cell format (write)

`array of string` — Array of user or group ids Similar to [multipleAttachments](/api/field-model#multiple-attachment) and [multipleSelects](/api/field-model#multi-select), this array-type field will override the current cell value when being updated. Be sure to spread the current cell value if you want to keep the currently selected collaborators.

### Field type and options

- `options`: `object`
- `type`: `"multipleCollaborators"`

## Multiple select (`multipleSelects`)

Array of selected option names.

When creating or updating records, if a choice string does not exactly match an existing option, the request will fail with an `INVALID_MULTIPLE_CHOICE_OPTIONS` error unless the `typecast` parameter is enabled. If `typecast` is enabled, a new choice will be created if one does not exactly match.

Similar to `multipleAttachments` and `multipleCollaborators`, this array-type field will override the current cell value when being updated. Be sure to spread the current cell value if you want to keep the currently selected choices.

### Cell format V1

`array of string` — Array of selected option names.

### Cell format V2 (webhooks)

- `array of objects`
  - `color` *(optional)*: `string` — Optional when the select field is configured to not use colors. Allowed values: "blueLight2", "cyanLight2", "tealLight2", "greenLight2", "yellowLight2", "orangeLight2", "redLight2", "pinkLight2", "purpleLight2", "grayLight2", "blueLight1", "cyanLight1", "tealLight1", "greenLight1", "yellowLight1", "orangeLight1", "redLight1", "pinkLight1", "purpleLight1", "grayLight1", "blueBright", "cyanBright", "tealBright", "greenBright", "yellowBright", "orangeBright", "redBright", "pinkBright", "purpleBright", "grayBright", "blueDark1", "cyanDark1", "tealDark1", "greenDark1", "yellowDark1", "orangeDark1", "redDark1", "pinkDark1", "purpleDark1", "grayDark1"
  - `id`: `string`
  - `name`: `string`

### Field type and options (read)

- `options`: `object`
  - `choices`: `array of objects`
    - `color` *(optional)*: `string` — Optional when the select field is configured to not use colors. Allowed values: "blueLight2", "cyanLight2", "tealLight2", "greenLight2", "yellowLight2", "orangeLight2", "redLight2", "pinkLight2", "purpleLight2", "grayLight2", "blueLight1", "cyanLight1", "tealLight1", "greenLight1", "yellowLight1", "orangeLight1", "redLight1", "pinkLight1", "purpleLight1", "grayLight1", "blueBright", "cyanBright", "tealBright", "greenBright", "yellowBright", "orangeBright", "redBright", "pinkBright", "purpleBright", "grayBright", "blueDark1", "cyanDark1", "tealDark1", "greenDark1", "yellowDark1", "orangeDark1", "redDark1", "pinkDark1", "purpleDark1", "grayDark1"
    - `id`: `string`
    - `name`: `string`
- `type`: `"multipleSelects"`

### Field type and options (write)

- `options`: `object`
  - `choices`: `array of objects`
    - `color` *(optional)*: `string` — Optional when creating an option.
    - `id` *(optional)*: `string` — This is not specified when creating new options, useful when specifing existing options (for example: reordering options, keeping old options and adding new ones, etc)
    - `name`: `string`
- `type`: `"multipleSelects"`

## Number (`number`)

A integer(whole number, e.g. 1, 32, 99) or decimal number showing decimal digits. Precision set with the field config.

### Cell format

`number`

### Field type and options

- `options`: `object`
  - `precision`: `number` — Indicates the number of digits shown to the right of the decimal point for this field. (0-8 inclusive)
- `type`: `"number"`

## Percent (`percent`)

Decimal number representing a percentage value. For example, the underlying cell value for 12.3% is 0.123.

### Cell format

`number`

### Field type and options

- `options`: `object`
  - `precision`: `number` — Indicates the number of digits shown to the right of the decimal point for this field. (0-8 inclusive)
- `type`: `"percent"`

## Phone (`phoneNumber`)

A telephone number, e.g. "(415) 555-9876".

### Cell format

`string`

### Field type and options

- `type`: `"phoneNumber"`

## Rating (`rating`)

A positive integer (e.g. "3 stars" is 3). A rating cannot be 0.

### Cell format

`number`

### Field type and options

Bases on a free or plus plan are limited to using the 'star' icon and 'yellowBright' color.

- `options`: `object`
  - `color`: `"yellowBright" | "orangeBright" | "redBright" | "pinkBright" | "purpleBright" | "blueBright" | "cyanBright" | "tealBright" | "greenBright" | "grayBright"` — The color of selected icons.
  - `icon`: `"star" | "heart" | "thumbsUp" | "flag" | "dot"` — The icon name used to display the rating.
  - `max`: `number` — The maximum value for the rating, from 1 to 10 inclusive.
- `type`: `"rating"`

## Rich text (`richText`)

### Cell format

`string`

### Field type and options

- `type`: `"richText"`

## Rollup (`rollup`)

A rollup allows you to summarize data from records that are linked to this table.

### Cell format V1 (read only)

`string | number | true`

### Cell format V2 (webhooks)

`any`

### Field type and options (read only)

- `options`: `object`
  - `fieldIdInLinkedTable` *(optional)*: `string` — The id of the field in the linked table
  - `isValid` *(optional)*: `boolean`
  - `recordLinkFieldId` *(optional)*: `string` — The linked field id
  - `referencedFieldIds` *(optional)*: `array of string` — The ids of any fields referenced in the rollup formula
  - `result` *(optional)*: `Field type and options | null` — The resulting field type and options for the rollup. See other field type configs on this page for the possible values. Can be null if invalid.
- `type`: `"rollup"`

## Single line text (`singleLineText`)

A single line of text.

### Cell format

`string`

### Field type and options

- `type`: `"singleLineText"`

## Single select (`singleSelect`)

Selected option name.

When creating or updating records, if the choice string does not exactly match an existing option, the request will fail with an `INVALID_MULTIPLE_CHOICE_OPTIONS` error unless the `typecast` parameter is enabled. If `typecast` is enabled, a new choice will be created if one does not exactly match.

### Cell format V1

`string`

### Cell format V2 (webhooks)

- `color` *(optional)*: `string` — Optional when the select field is configured to not use colors. Allowed values: "blueLight2", "cyanLight2", "tealLight2", "greenLight2", "yellowLight2", "orangeLight2", "redLight2", "pinkLight2", "purpleLight2", "grayLight2", "blueLight1", "cyanLight1", "tealLight1", "greenLight1", "yellowLight1", "orangeLight1", "redLight1", "pinkLight1", "purpleLight1", "grayLight1", "blueBright", "cyanBright", "tealBright", "greenBright", "yellowBright", "orangeBright", "redBright", "pinkBright", "purpleBright", "grayBright", "blueDark1", "cyanDark1", "tealDark1", "greenDark1", "yellowDark1", "orangeDark1", "redDark1", "pinkDark1", "purpleDark1", "grayDark1"
- `id`: `string`
- `name`: `string`

### Field type and options (read)

- `options`: `object`
  - `choices`: `array of objects`
    - `color` *(optional)*: `string` — Optional when the select field is configured to not use colors. Allowed values: "blueLight2", "cyanLight2", "tealLight2", "greenLight2", "yellowLight2", "orangeLight2", "redLight2", "pinkLight2", "purpleLight2", "grayLight2", "blueLight1", "cyanLight1", "tealLight1", "greenLight1", "yellowLight1", "orangeLight1", "redLight1", "pinkLight1", "purpleLight1", "grayLight1", "blueBright", "cyanBright", "tealBright", "greenBright", "yellowBright", "orangeBright", "redBright", "pinkBright", "purpleBright", "grayBright", "blueDark1", "cyanDark1", "tealDark1", "greenDark1", "yellowDark1", "orangeDark1", "redDark1", "pinkDark1", "purpleDark1", "grayDark1"
    - `id`: `string`
    - `name`: `string`
- `type`: `"singleSelect"`

### Field type and options (write)

- `options`: `object`
  - `choices`: `array of objects`
    - `color` *(optional)*: `string` — Optional when creating an option.
    - `id` *(optional)*: `string` — This is not specified when creating new options, useful when specifing existing options (for example: reordering options, keeping old options and adding new ones, etc)
    - `name`: `string`
- `type`: `"singleSelect"`

## Sync source (`externalSyncSource`)

Shows the name of the source that a record is synced from. This field is only available on synced tables.

### Cell format V1 (read only)

`string` — The sync source name.

### Cell format V2 (webhooks)

- `color` *(optional)*: `string`
- `id`: `string` — The id unique for this source within this base. **Not** the baseId.
- `name`: `string` — The sync source name.

### Field type and options

- `options`: `object`
  - `choices`: `array of objects`
    - `color` *(optional)*: `string` — Optional when the select field is configured to not use colors. Allowed values: "blueLight2", "cyanLight2", "tealLight2", "greenLight2", "yellowLight2", "orangeLight2", "redLight2", "pinkLight2", "purpleLight2", "grayLight2", "blueLight1", "cyanLight1", "tealLight1", "greenLight1", "yellowLight1", "orangeLight1", "redLight1", "pinkLight1", "purpleLight1", "grayLight1", "blueBright", "cyanBright", "tealBright", "greenBright", "yellowBright", "orangeBright", "redBright", "pinkBright", "purpleBright", "grayBright", "blueDark1", "cyanDark1", "tealDark1", "greenDark1", "yellowDark1", "orangeDark1", "redDark1", "pinkDark1", "purpleDark1", "grayDark1"
    - `id`: `string`
    - `name`: `string`
- `type`: `"externalSyncSource"`

## Url (`url`)

### Cell format

`string`

### Field type and options

- `type`: `"url"`

## Appendix: referenced models

Schemas referenced above by name, from the same OpenAPI spec (`components.schemas`).

### Date Dependency Metadata

Dependency metadata for a linked record.

- `buffer`: `number` — Buffer time between dependent tasks, in whole days (integer). Positive values indicate lag, negative values indicate lead.
- `dependencyType`: `"startToStart" | "startToFinish" | "finishToStart" | "finishToFinish"` — Type of dependency relationship between linked records.

### Timezone

One of `"utc"` | `"client"`, or an IANA timezone identifier from the list below (430 values).

<details><summary>Full IANA timezone list accepted by Airtable</summary>

`Africa/Abidjan`, `Africa/Accra`, `Africa/Addis_Ababa`, `Africa/Algiers`, `Africa/Asmara`, `Africa/Bamako`, `Africa/Bangui`, `Africa/Banjul`, `Africa/Bissau`, `Africa/Blantyre`, `Africa/Brazzaville`, `Africa/Bujumbura`, `Africa/Cairo`, `Africa/Casablanca`, `Africa/Ceuta`, `Africa/Conakry`, `Africa/Dakar`, `Africa/Dar_es_Salaam`, `Africa/Djibouti`, `Africa/Douala`, `Africa/El_Aaiun`, `Africa/Freetown`, `Africa/Gaborone`, `Africa/Harare`, `Africa/Johannesburg`, `Africa/Juba`, `Africa/Kampala`, `Africa/Khartoum`, `Africa/Kigali`, `Africa/Kinshasa`, `Africa/Lagos`, `Africa/Libreville`, `Africa/Lome`, `Africa/Luanda`, `Africa/Lubumbashi`, `Africa/Lusaka`, `Africa/Malabo`, `Africa/Maputo`, `Africa/Maseru`, `Africa/Mbabane`, `Africa/Mogadishu`, `Africa/Monrovia`, `Africa/Nairobi`, `Africa/Ndjamena`, `Africa/Niamey`, `Africa/Nouakchott`, `Africa/Ouagadougou`, `Africa/Porto-Novo`, `Africa/Sao_Tome`, `Africa/Tripoli`, `Africa/Tunis`, `Africa/Windhoek`, `America/Adak`, `America/Anchorage`, `America/Anguilla`, `America/Antigua`, `America/Araguaina`, `America/Argentina/Buenos_Aires`, `America/Argentina/Catamarca`, `America/Argentina/Cordoba`, `America/Argentina/Jujuy`, `America/Argentina/La_Rioja`, `America/Argentina/Mendoza`, `America/Argentina/Rio_Gallegos`, `America/Argentina/Salta`, `America/Argentina/San_Juan`, `America/Argentina/San_Luis`, `America/Argentina/Tucuman`, `America/Argentina/Ushuaia`, `America/Aruba`, `America/Asuncion`, `America/Atikokan`, `America/Bahia`, `America/Bahia_Banderas`, `America/Barbados`, `America/Belem`, `America/Belize`, `America/Blanc-Sablon`, `America/Boa_Vista`, `America/Bogota`, `America/Boise`, `America/Cambridge_Bay`, `America/Campo_Grande`, `America/Cancun`, `America/Caracas`, `America/Cayenne`, `America/Cayman`, `America/Chicago`, `America/Chihuahua`, `America/Costa_Rica`, `America/Creston`, `America/Cuiaba`, `America/Curacao`, `America/Danmarkshavn`, `America/Dawson`, `America/Dawson_Creek`, `America/Denver`, `America/Detroit`, `America/Dominica`, `America/Edmonton`, `America/Eirunepe`, `America/El_Salvador`, `America/Fort_Nelson`, `America/Fortaleza`, `America/Glace_Bay`, `America/Godthab`, `America/Goose_Bay`, `America/Grand_Turk`, `America/Grenada`, `America/Guadeloupe`, `America/Guatemala`, `America/Guayaquil`, `America/Guyana`, `America/Halifax`, `America/Havana`, `America/Hermosillo`, `America/Indiana/Indianapolis`, `America/Indiana/Knox`, `America/Indiana/Marengo`, `America/Indiana/Petersburg`, `America/Indiana/Tell_City`, `America/Indiana/Vevay`, `America/Indiana/Vincennes`, `America/Indiana/Winamac`, `America/Inuvik`, `America/Iqaluit`, `America/Jamaica`, `America/Juneau`, `America/Kentucky/Louisville`, `America/Kentucky/Monticello`, `America/Kralendijk`, `America/La_Paz`, `America/Lima`, `America/Los_Angeles`, `America/Lower_Princes`, `America/Maceio`, `America/Managua`, `America/Manaus`, `America/Marigot`, `America/Martinique`, `America/Matamoros`, `America/Mazatlan`, `America/Menominee`, `America/Merida`, `America/Metlakatla`, `America/Mexico_City`, `America/Miquelon`, `America/Moncton`, `America/Monterrey`, `America/Montevideo`, `America/Montserrat`, `America/Nassau`, `America/New_York`, `America/Nipigon`, `America/Nome`, `America/Noronha`, `America/North_Dakota/Beulah`, `America/North_Dakota/Center`, `America/North_Dakota/New_Salem`, `America/Nuuk`, `America/Ojinaga`, `America/Panama`, `America/Pangnirtung`, `America/Paramaribo`, `America/Phoenix`, `America/Port-au-Prince`, `America/Port_of_Spain`, `America/Porto_Velho`, `America/Puerto_Rico`, `America/Punta_Arenas`, `America/Rainy_River`, `America/Rankin_Inlet`, `America/Recife`, `America/Regina`, `America/Resolute`, `America/Rio_Branco`, `America/Santarem`, `America/Santiago`, `America/Santo_Domingo`, `America/Sao_Paulo`, `America/Scoresbysund`, `America/Sitka`, `America/St_Barthelemy`, `America/St_Johns`, `America/St_Kitts`, `America/St_Lucia`, `America/St_Thomas`, `America/St_Vincent`, `America/Swift_Current`, `America/Tegucigalpa`, `America/Thule`, `America/Thunder_Bay`, `America/Tijuana`, `America/Toronto`, `America/Tortola`, `America/Vancouver`, `America/Whitehorse`, `America/Winnipeg`, `America/Yakutat`, `America/Yellowknife`, `Antarctica/Casey`, `Antarctica/Davis`, `Antarctica/DumontDUrville`, `Antarctica/Macquarie`, `Antarctica/Mawson`, `Antarctica/McMurdo`, `Antarctica/Palmer`, `Antarctica/Rothera`, `Antarctica/Syowa`, `Antarctica/Troll`, `Antarctica/Vostok`, `Arctic/Longyearbyen`, `Asia/Aden`, `Asia/Almaty`, `Asia/Amman`, `Asia/Anadyr`, `Asia/Aqtau`, `Asia/Aqtobe`, `Asia/Ashgabat`, `Asia/Atyrau`, `Asia/Baghdad`, `Asia/Bahrain`, `Asia/Baku`, `Asia/Bangkok`, `Asia/Barnaul`, `Asia/Beirut`, `Asia/Bishkek`, `Asia/Brunei`, `Asia/Chita`, `Asia/Choibalsan`, `Asia/Colombo`, `Asia/Damascus`, `Asia/Dhaka`, `Asia/Dili`, `Asia/Dubai`, `Asia/Dushanbe`, `Asia/Famagusta`, `Asia/Gaza`, `Asia/Hebron`, `Asia/Ho_Chi_Minh`, `Asia/Hong_Kong`, `Asia/Hovd`, `Asia/Irkutsk`, `Asia/Istanbul`, `Asia/Jakarta`, `Asia/Jayapura`, `Asia/Jerusalem`, `Asia/Kabul`, `Asia/Kamchatka`, `Asia/Karachi`, `Asia/Kathmandu`, `Asia/Khandyga`, `Asia/Kolkata`, `Asia/Krasnoyarsk`, `Asia/Kuala_Lumpur`, `Asia/Kuching`, `Asia/Kuwait`, `Asia/Macau`, `Asia/Magadan`, `Asia/Makassar`, `Asia/Manila`, `Asia/Muscat`, `Asia/Nicosia`, `Asia/Novokuznetsk`, `Asia/Novosibirsk`, `Asia/Omsk`, `Asia/Oral`, `Asia/Phnom_Penh`, `Asia/Pontianak`, `Asia/Pyongyang`, `Asia/Qatar`, `Asia/Qostanay`, `Asia/Qyzylorda`, `Asia/Rangoon`, `Asia/Riyadh`, `Asia/Sakhalin`, `Asia/Samarkand`, `Asia/Seoul`, `Asia/Shanghai`, `Asia/Singapore`, `Asia/Srednekolymsk`, `Asia/Taipei`, `Asia/Tashkent`, `Asia/Tbilisi`, `Asia/Tehran`, `Asia/Thimphu`, `Asia/Tokyo`, `Asia/Tomsk`, `Asia/Ulaanbaatar`, `Asia/Urumqi`, `Asia/Ust-Nera`, `Asia/Vientiane`, `Asia/Vladivostok`, `Asia/Yakutsk`, `Asia/Yangon`, `Asia/Yekaterinburg`, `Asia/Yerevan`, `Atlantic/Azores`, `Atlantic/Bermuda`, `Atlantic/Canary`, `Atlantic/Cape_Verde`, `Atlantic/Faroe`, `Atlantic/Madeira`, `Atlantic/Reykjavik`, `Atlantic/South_Georgia`, `Atlantic/St_Helena`, `Atlantic/Stanley`, `Australia/Adelaide`, `Australia/Brisbane`, `Australia/Broken_Hill`, `Australia/Currie`, `Australia/Darwin`, `Australia/Eucla`, `Australia/Hobart`, `Australia/Lindeman`, `Australia/Lord_Howe`, `Australia/Melbourne`, `Australia/Perth`, `Australia/Sydney`, `Europe/Amsterdam`, `Europe/Andorra`, `Europe/Astrakhan`, `Europe/Athens`, `Europe/Belgrade`, `Europe/Berlin`, `Europe/Bratislava`, `Europe/Brussels`, `Europe/Bucharest`, `Europe/Budapest`, `Europe/Busingen`, `Europe/Chisinau`, `Europe/Copenhagen`, `Europe/Dublin`, `Europe/Gibraltar`, `Europe/Guernsey`, `Europe/Helsinki`, `Europe/Isle_of_Man`, `Europe/Istanbul`, `Europe/Jersey`, `Europe/Kaliningrad`, `Europe/Kiev`, `Europe/Kirov`, `Europe/Lisbon`, `Europe/Ljubljana`, `Europe/London`, `Europe/Luxembourg`, `Europe/Madrid`, `Europe/Malta`, `Europe/Mariehamn`, `Europe/Minsk`, `Europe/Monaco`, `Europe/Moscow`, `Europe/Nicosia`, `Europe/Oslo`, `Europe/Paris`, `Europe/Podgorica`, `Europe/Prague`, `Europe/Riga`, `Europe/Rome`, `Europe/Samara`, `Europe/San_Marino`, `Europe/Sarajevo`, `Europe/Saratov`, `Europe/Simferopol`, `Europe/Skopje`, `Europe/Sofia`, `Europe/Stockholm`, `Europe/Tallinn`, `Europe/Tirane`, `Europe/Ulyanovsk`, `Europe/Uzhgorod`, `Europe/Vaduz`, `Europe/Vatican`, `Europe/Vienna`, `Europe/Vilnius`, `Europe/Volgograd`, `Europe/Warsaw`, `Europe/Zagreb`, `Europe/Zaporozhye`, `Europe/Zurich`, `Indian/Antananarivo`, `Indian/Chagos`, `Indian/Christmas`, `Indian/Cocos`, `Indian/Comoro`, `Indian/Kerguelen`, `Indian/Mahe`, `Indian/Maldives`, `Indian/Mauritius`, `Indian/Mayotte`, `Indian/Reunion`, `Pacific/Apia`, `Pacific/Auckland`, `Pacific/Bougainville`, `Pacific/Chatham`, `Pacific/Chuuk`, `Pacific/Easter`, `Pacific/Efate`, `Pacific/Enderbury`, `Pacific/Fakaofo`, `Pacific/Fiji`, `Pacific/Funafuti`, `Pacific/Galapagos`, `Pacific/Gambier`, `Pacific/Guadalcanal`, `Pacific/Guam`, `Pacific/Honolulu`, `Pacific/Kanton`, `Pacific/Kiritimati`, `Pacific/Kosrae`, `Pacific/Kwajalein`, `Pacific/Majuro`, `Pacific/Marquesas`, `Pacific/Midway`, `Pacific/Nauru`, `Pacific/Niue`, `Pacific/Norfolk`, `Pacific/Noumea`, `Pacific/Pago_Pago`, `Pacific/Palau`, `Pacific/Pitcairn`, `Pacific/Pohnpei`, `Pacific/Port_Moresby`, `Pacific/Rarotonga`, `Pacific/Saipan`, `Pacific/Tahiti`, `Pacific/Tarawa`, `Pacific/Tongatapu`, `Pacific/Wake`, `Pacific/Wallis`

</details>

### Field type and options

Where `result` above is typed `Field type and options`, it is the field config of any of the
field types on this page (a `type` plus its `options`, as documented per type).
