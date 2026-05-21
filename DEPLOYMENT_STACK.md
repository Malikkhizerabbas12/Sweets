# EarthSweets Production Stack

## Services

- Stripe: card payments through Checkout.
- Resend: transactional admin/order emails.
- PostHog: analytics events from backend and admin panel.
- Inngest: async email jobs and future queues.
- Vercel: deploy `backend` and `admin` as separate projects.
- Namecheap: domain DNS pointed to Vercel.

## Vercel

Create one Vercel project from `backend` and one from `admin`.

Backend environment:

- `APP_URL`: public admin/store URL used by Stripe redirects.
- `STRIPE_SECRET_KEY`
- `STRIPE_WEBHOOK_SECRET`
- `RESEND_API_KEY`
- `RESEND_FROM`
- `ADMIN_EMAIL`
- `INNGEST_APP_ID`
- `INNGEST_EVENT_KEY`
- `INNGEST_SIGNING_KEY`
- `POSTHOG_API_KEY`
- `POSTHOG_HOST`
- database and Supabase variables from `backend/.env.example`

Admin environment:

- `VITE_API_BASE`: backend API URL ending in `/api`
- `VITE_POSTHOG_KEY`
- `VITE_POSTHOG_HOST`

## Stripe

Set the webhook endpoint to:

```text
https://your-backend-domain.com/api/stripe/webhook
```

Subscribe to:

```text
checkout.session.completed
```

## Inngest

Point Inngest to:

```text
https://your-backend-domain.com/api/inngest
```

## Namecheap DNS

In Namecheap Advanced DNS, point the domain to Vercel:

- `A` record for `@`: `76.76.21.21`
- `CNAME` record for `www`: `cname.vercel-dns.com`

Then add the domain inside the Vercel project settings.
