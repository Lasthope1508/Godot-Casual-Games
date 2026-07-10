# Agent Instructions

## Browser Sessions

- For tasks that require an existing logged-in browser session, use the user's Chrome remote debugging session first.
- Do not use the in-app browser for login/session-dependent tasks such as GoDaddy, Firebase Console, Cloudflare, ad accounts, payment/admin dashboards, or any site where the user says Chrome is already logged in.
- Check Chrome debug ports before opening another browser. Common local ports: `9222`, `9223`.
- Use the in-app browser only for session-free browsing, local static checks, screenshots, or when the user explicitly asks for it.
- If Chrome debug session is unavailable, state that clearly and ask the user to open Chrome with remote debugging instead of silently falling back to the in-app browser.
