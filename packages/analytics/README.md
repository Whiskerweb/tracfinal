# @traaaction/analytics

Client-side JavaScript SDK for tracking conversion analytics with Traaaction.

> **Note**: This is an independent fork of `@dub/analytics`, adapted for Traaaction's infrastructure.

## Installation

```bash
npm install @traaaction/analytics
# or
pnpm add @traaaction/analytics
# or
yarn add @traaaction/analytics
```

## Quick Start

### React / Next.js

```tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics 
          apiHost="https://api.traaaction.com"
          domainsConfig={{
            refer: "traaaction.com",
          }}
        />
      </body>
    </html>
  );
}
```

### Vanilla JavaScript

```html
<!-- Load the script -->
<script src="https://assets.traaaction.com/analytics.js"></script>

<!-- Track events -->
<script>
  // Track a lead conversion
  window.traaaction.trackLead({
    eventName: "Sign Up",
    customerExternalId: "user_123",
    customerEmail: "user@example.com"
  });

  // Track a sale conversion
  window.traaaction.trackSale({
    eventName: "Purchase",
    customerExternalId: "user_123",
    amount: 99.99,
    currency: "USD"
  });
</script>
```

## Configuration

### Props

#### `apiHost`

The API host to use for tracking. 

- Default: `https://api.traaaction.com`
- Example: `https://api.traaaction.com` or `/_proxy/traaaction` for local development

#### `domainsConfig`

Configuration for tracking domains:

```typescript
{
  refer?: string;        // Short domain for referral tracking (default: "traaaction.com")
  site?: string;         // Domain for site visit tracking
  outbound?: string[];   // Domains for cross-domain tracking
}
```

#### `cookieOptions`

Cookie configuration:

```typescript
{
  domain?: string;       // Cookie domain (e.g., ".traaaction.com")
  expires?: Date;        // Expiration date
  expiresInDays?: number; // Days until expiration (default: 90)
  path?: string;         // Cookie path (default: "/")
}
```

#### `attributionModel`

Attribution model to use:

- `first-click` - Credit the first touchpoint
- `last-click` - Credit the last touchpoint (default)

#### `queryParam`

Query parameter to listen for referral tracking (default: `via`)

Examples: `?via=john`, `?ref=jane`

## API

### `trackLead(data)`

Track a lead conversion event.

```typescript
window.traaaction.trackLead({
  eventName: string;              // Required: Event name
  customerExternalId: string;     // Required: Customer ID
  customerName?: string;          // Optional: Customer name
  customerEmail?: string;         // Optional: Customer email
  eventQuantity?: number;         // Optional: Event quantity
  metadata?: Record<string, any>; // Optional: Custom metadata
});
```

### `trackSale(data)`

Track a sale conversion event.

```typescript
window.traaaction.trackSale({
  eventName: string;              // Required: Event name
  customerExternalId: string;     // Required: Customer ID
  amount: number;                 // Required: Sale amount
  currency?: string;              // Optional: Currency code (default: "USD")
  customerName?: string;          // Optional: Customer name
  customerEmail?: string;         // Optional: Customer email
  paymentProcessor?: string;      // Optional: Payment processor
  invoiceId?: string;             // Optional: Invoice ID
  metadata?: Record<string, any>; // Optional: Custom metadata
});
```

## Examples

### Next.js App Router

```tsx
// app/layout.tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics />
      </body>
    </html>
  );
}
```

### Next.js with Custom Configuration

```tsx
import { Analytics } from '@traaaction/analytics/react';

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>
        {children}
        <Analytics
          apiHost={
            process.env.NEXT_PUBLIC_VERCEL_ENV === "production"
              ? "https://api.traaaction.com"
              : "/_proxy/traaaction"
          }
          cookieOptions={{
            domain: process.env.VERCEL === "1" ? ".traaaction.com" : "localhost",
            expiresInDays: 90,
          }}
          domainsConfig={{
            refer: process.env.NEXT_PUBLIC_APP_SHORT_DOMAIN || "traaaction.com",
          }}
          attributionModel="last-click"
          queryParam="via"
        />
      </body>
    </html>
  );
}
```

### Programmatic Usage (React)

```tsx
import { useEffect } from 'react';
import { init } from '@traaaction/analytics';

function MyComponent() {
  useEffect(() => {
    const tracker = init({
      apiHost: 'https://api.traaaction.com',
    });

    // Track events programmatically
    tracker.trackLead({
      eventName: 'Newsletter Signup',
      customerExternalId: 'user_456',
      customerEmail: 'user@example.com',
    });
  }, []);

  return <div>My Component</div>;
}
```

### HTML/JavaScript (Standalone)

```html
<!DOCTYPE html>
<html>
<head>
  <title>My App</title>
</head>
<body>
  <h1>Welcome</h1>
  
  <!-- Load Traaaction Analytics -->
  <script src="https://assets.traaaction.com/analytics.js"></script>
  
  <script>
    // Track a conversion when user signs up
    document.querySelector('#signup-button').addEventListener('click', () => {
      window.traaaction.trackLead({
        eventName: 'Sign Up',
        customerExternalId: 'user_' + Date.now(),
        customerEmail: document.querySelector('#email').value,
      });
    });

    // Track a sale when user purchases
    document.querySelector('#purchase-button').addEventListener('click', () => {
      window.traaaction.trackSale({
        eventName: 'Purchase',
        customerExternalId: 'user_' + Date.now(),
        amount: 99.99,
        currency: 'USD',
      });
    });
  </script>
</body>
</html>
```

## Environment Variables

You can configure the SDK using environment variables:

```bash
# API host (required in production)
NEXT_PUBLIC_API_HOST="https://api.traaaction.com"

# Tracking domain
NEXT_PUBLIC_TRACKING_DOMAIN="traaaction.com"

# App domain (used to construct API host if NEXT_PUBLIC_API_HOST is not set)
NEXT_PUBLIC_APP_DOMAIN="traaaction.com"
```

## Development

```bash
# Install dependencies
pnpm install

# Build the package
pnpm build

# Watch mode
pnpm dev

# Type check
pnpm lint
```

## License

AGPL-3.0-or-later

## Credits

This package is based on [@dub/analytics](https://github.com/dubinc/analytics) and adapted for Traaaction's independent infrastructure.
