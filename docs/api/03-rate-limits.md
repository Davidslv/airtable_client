# Airtable Web API — Rate Limits

> Source: https://airtable.com/developers/web/api/rate-limits
> Retrieved: 2026-07-18

## Limits

- The API is limited to **5 requests per second, per base**.
- There is a separate limit of **50 requests per second for all traffic using personal access tokens from a given user or service account**.

## 429 behavior

If you exceed a rate limit, you will receive a **429** status code, and will need to **wait 30 seconds before subsequent requests will succeed**.

Guidance from the page: upon receiving a 429 response, integrations should "back-off and wait before retrying the API request".

## Notes

- Airtable reserves the right to modify these constraints and may introduce additional restrictions based on pricing tiers.
- The official JavaScript client (airtable.js) has built-in retry and back-off mechanisms.
- If you anticipate a higher read volume, Airtable recommends using a caching proxy.
