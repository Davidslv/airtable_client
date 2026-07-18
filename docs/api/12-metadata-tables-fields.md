# Airtable Web API — Table and Field Metadata Endpoints

Sources (retrieved 2026-07-18):
- https://airtable.com/developers/web/api/create-table
- https://airtable.com/developers/web/api/update-table
- https://airtable.com/developers/web/api/create-field
- https://airtable.com/developers/web/api/update-field

---

## Create table

```
POST https://api.airtable.com/v0/meta/bases/{baseId}/tables
```

Creates a new table in the specified base.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:write`
- Minimum user role: base creator
- Available on all billing plans

### Path parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `baseId` | string | The base identifier |

### Request body

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | The table name |
| `description` | string | No | If provided, must be non-empty and no longer than 20,000 characters |
| `fields` | array | Yes | A list of JSON objects representing the fields in the table |

Each field object:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | Field name |
| `type` | string | Yes | Field type (see field types documentation) |
| `description` | string | No | Field description |
| `options` | object | No | Type-specific configuration |

### Request example

```sh
curl -X POST "https://api.airtable.com/v0/meta/bases/{baseId}/tables" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "description": "A to-do list of places to visit",
    "fields": [
      {
        "description": "Name of the apartment",
        "name": "Name",
        "type": "singleLineText"
      },
      {
        "name": "Address",
        "type": "singleLineText"
      },
      {
        "name": "Visited",
        "options": {
          "color": "greenBright",
          "icon": "check"
        },
        "type": "checkbox"
      }
    ],
    "name": "Apartments"
  }'
```

### Response (table model)

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Table identifier |
| `name` | string | Yes | Table name |
| `description` | string | No | Table description |
| `primaryFieldId` | string | Yes | The first column in the table and every view |
| `dateDependencySettings` | object | No | Date dependency settings, if configured |
| `fields` | array | Yes | Field objects (`id`, `name`, optional `type`, `description`, `options`) |
| `views` | array | Yes | View objects |

View object: `id` (string, required), `type` (string, required — grid, form, calendar, gallery, kanban, timeline, block), `name` (string, required), `visibleFieldIds` (array, optional — grid views only: list of visible, non-hidden field IDs).

### Response example

```json
{
  "description": "A to-do list of places to visit",
  "fields": [
    {
      "description": "Name of the apartment",
      "id": "fld1VnoyuotSTyxW1",
      "name": "Name",
      "type": "singleLineText"
    },
    {
      "id": "fldoi0c3GaRQJ3xnI",
      "name": "Address",
      "type": "singleLineText"
    },
    {
      "id": "fldumZe00w09RYTW6",
      "name": "Visited",
      "options": {
        "color": "redBright",
        "icon": "star"
      },
      "type": "checkbox"
    }
  ],
  "id": "tbltp8DGLhqbUmjK1",
  "name": "Apartments",
  "primaryFieldId": "fld1VnoyuotSTyxW1",
  "views": [
    {
      "id": "viwQpsuEDqHFqegkp",
      "name": "Grid view",
      "type": "grid"
    }
  ]
}
```

---

## Update table

```
PATCH https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableIdOrName}
```

Updates the name and/or description of a table.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:write`
- Minimum user role: base creator
- Available on all billing plans

### Path parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `baseId` | string | Base identifier |
| `tableIdOrName` | string | Table identifier or name |

### Request body

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | No | New table name |
| `description` | string | No | New description; must be a string no longer than 20,000 characters |
| `dateDependencySettings` | object | No | Date dependency configuration |

### Request example

```sh
curl -X PATCH "https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableIdOrName}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "description": "I was changed!",
    "name": "Apartments (revised)"
  }'
```

### Response

Returns the full updated table model (same shape as the create table response): `id`, `name`, `description`, `primaryFieldId`, optional `dateDependencySettings`, `fields`, `views`.

### Response example

```json
{
  "description": "I was changed!",
  "fields": [
    {
      "id": "fld1VnoyuotSTyxW1",
      "name": "Name",
      "type": "singleLineText"
    },
    {
      "id": "fldoi0c3GaRQJ3xnI",
      "name": "Address",
      "type": "singleLineText"
    },
    {
      "id": "fldumZe00w09RYTW6",
      "name": "Visited",
      "options": {
        "color": "redBright",
        "icon": "star"
      },
      "type": "checkbox"
    }
  ],
  "id": "tbltp8DGLhqbUmjK1",
  "name": "Apartments (revised)",
  "primaryFieldId": "fld1VnoyuotSTyxW1",
  "views": [
    {
      "id": "viwQpsuEDqHFqegkp",
      "name": "Grid view",
      "type": "grid"
    }
  ]
}
```

---

## Create field

```
POST https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableId}/fields
```

Creates a new column in the specified table.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:write`
- Minimum user role: base creator
- Available on all billing plans

### Path parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `baseId` | string | Base identifier |
| `tableId` | string | Table identifier |

### Request body

All field types require:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | The name of the field (column) |
| `type` | string | Yes | Field type identifier |
| `description` | string | No | Max 20,000 characters |
| `options` | object | Varies by type | Type-specific configuration |

`options` requirements vary by field type, for example:

- `checkbox`, `rating`: require `options` with `color` and `icon`
- `number`, `percent`, `currency`, `duration`: require `options` with precision/format settings
- `date`, `dateTime`: require `options` with format and timezone configuration
- `singleSelect`, `multipleSelects`: require `options.choices` array
- `multipleRecordLinks`: requires `options.linkedTableId`
- `formula`, `rollup`, `count`, `lookup`: require type-specific `options` configurations

See the field model documentation for the full per-type option schemas.

### Request example

```sh
curl -X POST "https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableId}/fields" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "description": "Whether I have visited this apartment yet.",
    "name": "Visited",
    "options": {
      "color": "greenBright",
      "icon": "check"
    },
    "type": "checkbox"
  }'
```

### Response

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Unique field identifier |
| `name` | string | Yes | Field name |
| `type` | string | No | Field type designation |
| `description` | string | No | Field description |
| `options` | object | No | Type-specific configuration |

### Response example

```json
{
  "description": "Whether I have visited this apartment yet.",
  "id": "fldumZe00w09RYTW6",
  "name": "Visited",
  "options": {
    "color": "redBright",
    "icon": "star"
  },
  "type": "checkbox"
}
```

---

## Update field

```
PATCH https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableId}/fields/{columnId}
```

Updates the name, description, and/or (for formula fields) formula of a field. At least one of the body fields must be specified.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:write`
- Minimum user role: base creator
- Available on all billing plans

### Path parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `baseId` | string | Base identifier |
| `tableId` | string | Table identifier |
| `columnId` | string | Field (column) identifier |

### Request body

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | No | The new name for the field |
| `description` | string | No | The new description for the field; must be a string no longer than 20,000 characters |
| `options` | object | No | Type-specific field options |
| `options.formula` | string | No | The new formula expression (formula fields only). Field references can use field IDs or field names |

### Request example

```sh
curl -X PATCH "https://api.airtable.com/v0/meta/bases/{baseId}/tables/{tableId}/fields/{columnId}" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "description": "I was changed!",
    "name": "Apartments (revised)"
  }'
```

### Response

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Field identifier |
| `name` | string | Yes | Updated field name |
| `type` | string | No | Field type designation |
| `description` | string | No | Updated field description |
| `options` | object | No | Field-specific configuration |

### Response example

```json
{
  "description": "I was changed!",
  "id": "fldoi0c3GaRQJ3xnI",
  "name": "Name (revised)",
  "type": "singleLineText"
}
```

### Response example (formula field)

```json
{
  "id": "fldoi0c3GaRQJ3xnI",
  "name": "Total",
  "options": {
    "formula": "{fldXXXXXXXXXXXXXX} * {fldYYYYYYYYYYYYYY}",
    "isValid": true,
    "referencedFieldIds": [],
    "result": null
  },
  "type": "formula"
}
```
