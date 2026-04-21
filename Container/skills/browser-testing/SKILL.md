---
name: browser-testing
description: Browser automation and testing via Playwright CLI and programmatic API.
license: MIT
compatibility: opencode
metadata:
  audience: developers
  workflow: testing
---

# Browser Testing

From oh-my-openagent's dev-browser + playwright-cli. Playwright CLI, not MCP.

## Setup

```bash
npx playwright install chromium
```

## CLI (No Code Needed)

```bash
npx playwright screenshot https://example.com shot.png
npx playwright pdf https://example.com page.pdf
npx playwright open https://example.com          # debug
npx playwright codegen https://example.com        # record
```

## Selectors (Priority Order)

1. `data-testid` (most stable)
2. ARIA role: `getByRole('button', { name: 'Submit' })`
3. Text: `getByText('Login')`
4. CSS (last resort)

## Core Patterns

```typescript
await expect(page.getByRole('heading')).toBeVisible();
await expect(page).toHaveURL('/dashboard');
await page.route('**/api/users', r => r.fulfill({ json: [{ id: 1 }] }));
const ctx = await browser.newContext({ ...devices['iPhone 14'] });
```

- Auto-wait default. `waitForSelector` only for WebSocket/animation delays.
- Parallel: `test.describe.parallel` for independent tests
- Screenshot on failure: `use: { screenshot: 'only-on-failure' }`
- Trace: `npx playwright show-trace trace.zip`
- Headed debug: `npx playwright test --headed`

## Page Objects

Use when 3+ tests share same page interactions.

```typescript
class LoginPage {
  constructor(private page: Page) {}
  async login(user: string, pass: string) {
    await this.page.getByLabel('Email').fill(user);
    await this.page.getByLabel('Password').fill(pass);
    await this.page.getByRole('button', { name: 'Sign in' }).click();
  }
}
```
