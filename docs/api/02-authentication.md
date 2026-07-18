# Airtable Web API — Authentication

> Sources:
> - https://airtable.com/developers/web/api/authentication
> - https://airtable.com/developers/web/api/scopes
> Retrieved: 2026-07-18

## Basics

Airtable's API uses token-based authentication. Requests are authenticated by including the token in the HTTP `Authorization` bearer token header:

```
curl https://api.airtable.com/v0/YOUR_BASE_ID/YOUR_TABLE_ID_OR_NAME \
  -H "Authorization: Bearer YOUR_TOKEN"
```

- All API requests require authentication and must use HTTPS.
- The legacy `api_key` URL parameter approach is no longer supported for personal access tokens and OAuth access tokens.

## Types of token

> "As of February 1st 2024, the deprecation period for Airtable API keys has ended."

Personal access tokens and OAuth access tokens are the currently supported authentication approaches.

### Personal access tokens (PATs)

- Suit individual development scenarios: integrations built for yourself, clients, or your organization.
- Created and managed at `https://airtable.com/create/tokens` (or through the enterprise admin panel for service accounts).
- They act as your user account and should not be shared externally.

### OAuth access tokens

- Serve integrations where other users authorize your service to access their Airtable data.
- Register your integration at `https://airtable.com/create/oauth`; tokens then become available through the OAuth grant flow.
- Integrations allowing third-party user access to Airtable must implement OAuth.

## Scopes and resources/access

Tokens represent the authorizing user's account with specific constraints:

- **Scopes** determine permitted actions.
- **Resources/access** specify which bases and workspaces the token can reach; individual or all bases/workspaces can be granted.

Example: updating a record requires the granting user to have editor access, plus the token must possess the appropriate scope and base access.

Personal access token configuration happens at `/create/tokens`. OAuth developers specify requested scopes at `/create/oauth`, while end-users determine resource permissions.

Enterprise users may see additional resource/access options:

- **Add all resources** — provides access to all workspaces and bases the user currently can reach.
- **Add a specific organization** — grants access to all workspaces and bases under a specific organization (admin access required).

## Scopes reference

> "Scopes control what actions a token can perform." Tokens can only access endpoints matching their granted scopes, and users must also possess the necessary permissions for those resources.

### Basic scopes (available to all users)

| Scope | Description |
|---|---|
| `data.records:read` | See the data in records |
| `data.records:write` | Create, edit, and delete records |
| `data.recordComments:read` | See comments in records |
| `data.recordComments:write` | Create, edit, and delete record comments |
| `schema.bases:read` | See the structure of a base, like table names or field types |
| `schema.bases:write` | Edit the structure of a base, like adding new fields or tables |
| `workspacesAndBases:read` | View metadata about workspaces, bases, and views including collaborators |
| `webhook:manage` | View, create, delete webhooks for a base |
| `block:manage` | Create new releases and submissions for custom extensions |
| `user.email:read` | See the user's email address |

### Enterprise member scopes

> "The following scopes are only available to users on an enterprise account:"

| Scope | Description |
|---|---|
| `enterprise.groups:read` | View information about user groups under the enterprise, their access, and their members |
| `workspacesAndBases:write` | Edit metadata of workspaces and bases, including collaborators, invites, views, and extensions |
| `workspacesAndBases.shares:manage` | View, enable, disable and delete share links for bases. Note: share links can be used to view the data in the base. |

### Enterprise admin scopes

> "The following scopes are only available to enterprise admins:"

| Scope | Description |
|---|---|
| `enterprise.scim.usersAndGroups:manage` | Manage organizational users and groups via SCIM APIs (provisioning and deprovisioning) |
| `enterprise.auditLogs:read` | View the organization's audit logs |
| `enterprise.changeEvents:read` | View the organization's change events |
| `enterprise.exports:manage` | Manage organizational data exports, including eDiscovery exports |
| `enterprise.account:read` | View data about the enterprise account, including workspace ids, users, groups and email domains |
| `enterprise.account:write` | Edit data about the enterprise account, including creating descendant enterprise accounts |
| `enterprise.user:read` | View enterprise user account information including ID, name, email, and accessible bases |
| `enterprise.user:write` | Manage enterprise users (provisioning, deactivation, and deletion) |
| `enterprise.groups:manage` | Manage user groups under the enterprise, including moving them |
| `workspacesAndBases:manage` | Manage workspaces and bases under the enterprise, including moving them |
| `hyperDB.records:read` | Read records in the user's HyperDB tables |
| `hyperDB.records:write` | Write records to the user's HyperDB tables |
