# Airtable Web API — Base Metadata Endpoints

Sources (retrieved 2026-07-18):
- https://airtable.com/developers/web/api/list-bases
- https://airtable.com/developers/web/api/get-base-schema
- https://airtable.com/developers/web/api/create-base

---

## List bases

```
GET https://api.airtable.com/v0/meta/bases
```

Returns the list of bases the token can access, in order of most recent to least recent access. Returns up to 1000 bases per request; paginate with `offset`.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:read`
- Minimum user role: base read-only access
- Available on all billing plans

### Query parameters

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `offset` | string | No | Pagination cursor for requesting additional pages |

### Request example

```sh
curl "https://api.airtable.com/v0/meta/bases" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Response

Root-level fields:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `bases` | array of objects | Yes | Collection of accessible bases |
| `offset` | string | No | Pagination token to pass for the next page request |

Base object:

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Unique identifier for the base (`appXXXXXXXXXXXXXX`) |
| `name` | string | Yes | Display name of the base |
| `permissionLevel` | string | Yes | One of `none`, `read`, `comment`, `edit`, `create`, `interfaceOnly` |

### Response example

```json
{
  "bases": [
    {
      "id": "appLkNDICXNqxSDhG",
      "name": "Apartment Hunting",
      "permissionLevel": "create"
    },
    {
      "id": "appSW9R5uCNmRmfl6",
      "name": "Project Tracker",
      "permissionLevel": "edit"
    }
  ],
  "offset": "itr23sEjsdfEr3282/appSW9R5uCNmRmfl6"
}
```

---

## Get base schema

```
GET https://api.airtable.com/v0/meta/bases/{baseId}/tables
```

Returns the schema of the tables in the specified base.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:read`
- Minimum user role: base read-only access
- Available on all billing plans

### Path parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `baseId` | string | The identifier for the base |

### Query parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `include` | array | Optional. Accepts `"visibleFieldIds"` to include visible field IDs on view objects (grid views only) |

### Request example

```sh
curl "https://api.airtable.com/v0/meta/bases/{baseId}/tables" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Response

Root object contains a `tables` array of table objects.

Table object:

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Table identifier (`tblXXXXXXXXXXXXXX`) |
| `name` | string | Table display name |
| `description` | string (optional) | Table description |
| `primaryFieldId` | string | ID of the primary field |
| `fields` | array | Array of field objects |
| `views` | array | Array of view objects |

Field object:

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | Field identifier (`fldXXXXXXXXXXXXXX`) |
| `name` | string | Field name |
| `type` | string | Field type (e.g. `singleLineText`, `multipleAttachments`, `multipleRecordLinks`) |
| `description` | string (optional) | Field description |
| `options` | object (optional) | Type-specific configuration options |

View object:

| Field | Type | Description |
|-------|------|-------------|
| `id` | string | View identifier (`viwXXXXXXXXXXXXXX`) |
| `name` | string | View name |
| `type` | string | View type (e.g. `grid`) |

### Response example

```json
{
  "tables": [
    {
      "description": "Apartments to track.",
      "fields": [
        {
          "description": "Name of the apartment",
          "id": "fld1VnoyuotSTyxW1",
          "name": "Name",
          "type": "singleLineText"
        },
        {
          "id": "fldoaIqdn5szURHpw",
          "name": "Pictures",
          "options": {
            "isReversed": false
          },
          "type": "multipleAttachments"
        },
        {
          "id": "fldumZe00w09RYTW6",
          "name": "District",
          "options": {
            "inverseLinkFieldId": "fldWnCJlo2z6ttT8Y",
            "isReversed": false,
            "linkedTableId": "tblK6MZHez0ZvBChZ",
            "prefersSingleRecordLink": true
          },
          "type": "multipleRecordLinks"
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
  ]
}
```

---

## Create base

```
POST https://api.airtable.com/v0/meta/bases
```

Creates a new base with the provided tables.

### Authentication & permissions

- Authentication: personal access token or OAuth integration
- Required scope: `schema.bases:write`
- Minimum user role: workspace creator
- Available on all billing plans

### Request body

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | string | Yes | The name for the new base |
| `workspaceId` | string | Yes | The workspace in which to create the base |
| `tables` | array of table config objects | Yes | Tables to create with the base |

Table config constraints:

- At least one table and field must be specified.
- The first field in the `fields` array is the primary field and must be a supported primary field type.
- Field names must be case-insensitive unique within each table.
- A default grid view is auto-generated with all fields visible.

Each table config object: `name` (string, required), `description` (string, optional), `fields` (array of field configs: `name`, `type`, optional `description`, optional `options`).

### Request example

```sh
curl -X POST "https://api.airtable.com/v0/meta/bases" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  --data '{
    "name": "Apartment Hunting",
    "tables": [
      {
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
      }
    ],
    "workspaceId": "wspmhESAta6clCCwF"
  }'
```

### Response

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | string | Yes | Base identifier, unique per base |
| `tables` | array of table models | Yes | Schema for the created tables |

### Response example

```json
{
  "id": "appLkNDICXNqxSDhG",
  "tables": [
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
  ]
}
```
