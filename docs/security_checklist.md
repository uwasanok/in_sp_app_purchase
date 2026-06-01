# Security Checklist

- Verify every purchase on the server.
- Do not trust product IDs, prices, or entitlement data from the client.
- Require authenticated requests to `/billing/purchase`.
- Store fulfilled purchase tokens / transaction IDs.
- Make entitlement application idempotent.
- Keep Apple shared secrets out of source control.
- Keep Google service account JSON out of source control.
- Restrict the Google service account to the minimum required permissions.
- Log provider response status, but do not log full purchase tokens in production.
- Add App Store Server Notifications and Real-time Developer Notifications for long-lived subscriptions.
- Reconcile subscriptions periodically on the server.
