import { createHash, randomBytes } from 'node:crypto';
import { test, expect, request as playwrightRequest, type APIRequestContext } from '@playwright/test';
import { env } from '../../src/env';
import { signup, TEST_PASSWORD } from '../../src/api';

/**
 * ADR-013: an MCP client such as Claude connects with "Sign in with SwiftDrop", through nginx like in production.
 * Discovery → dynamic registration → sign-in → consent → code + PKCE → tools on /mcp → rotating refresh token.
 */

const base = env.frontendUrl;
const redirectUri = 'http://127.0.0.1:33418/callback';

function pkce() {
  const verifier = randomBytes(48).toString('base64url');
  const challenge = createHash('sha256').update(verifier).digest('base64url');
  return { verifier, challenge };
}

function query(location: string) {
  return new URL(location).searchParams;
}

async function rpc(api: APIRequestContext, token: string, id: number, method: string, params: object = {}) {
  const response = await api.post(`${base}/mcp`, {
    headers: { Authorization: `Bearer ${token}`, Accept: 'application/json, text/event-stream' },
    data: { jsonrpc: '2.0', id, method, params },
  });
  expect(response.status()).toBe(200);
  return (await response.json()).result;
}

test('aiAppConnectsWithSignInWithSwiftDropAndCallsTools', async ({ request }) => {
  const customer = await signup(request, 'mcp');
  // A fresh context keeps the sign-in cookie of this "browser" only
  const browser = await playwrightRequest.newContext({ maxRedirects: 0 });
  try {
    // 1. Without a token /mcp says where to sign in
    const anonymous = await browser.post(`${base}/mcp`, {
      headers: { Accept: 'application/json, text/event-stream' },
      data: { jsonrpc: '2.0', id: 1, method: 'tools/list' },
    });
    expect(anonymous.status()).toBe(401);
    const metadataUrl = /resource_metadata="([^"]+)"/.exec(anonymous.headers()['www-authenticate'] ?? '')?.[1];
    expect(metadataUrl).toBe(`${base}/.well-known/oauth-protected-resource/mcp`);

    // 2. Discovery documents
    const resource = await (await browser.get(metadataUrl!)).json();
    expect(resource.resource).toBe(`${base}/mcp`);
    const server = await (await browser.get(`${resource.authorization_servers[0]}/.well-known/oauth-authorization-server`)).json();
    expect(server.registration_endpoint).toBe(`${base}/oauth2/register`);

    // 3. Dynamic client registration (public client)
    const registered = await browser.post(server.registration_endpoint, {
      data: {
        client_name: 'E2E MCP client', redirect_uris: [redirectUri], grant_types: ['authorization_code', 'refresh_token'],
        response_types: ['code'], token_endpoint_auth_method: 'none',
        // Claude sends a scope when it registers
        scope: resource.scopes_supported.join(' '),
      },
    });
    expect(registered.status()).toBe(201);
    const clientId = (await registered.json()).client_id as string;

    // 4. Authorize → sign in → consent
    const { verifier, challenge } = pkce();
    const authorizeUrl = `${server.authorization_endpoint}?${new URLSearchParams({
      response_type: 'code', client_id: clientId, redirect_uri: redirectUri, state: 'e2e-state', scope: 'mcp',
      code_challenge: challenge, code_challenge_method: 'S256', resource: resource.resource,
    })}`;
    const toLogin = await browser.get(authorizeUrl, { headers: { Accept: 'text/html' } });
    expect(toLogin.status()).toBe(302);
    expect(toLogin.headers().location).toBe(`${base}/oauth2/login`);

    const loginPage = await (await browser.get(`${base}/oauth2/login`)).text();
    expect(loginPage).toContain('E2E MCP client');
    const csrf = /name="_csrf" value="([^"]+)"/.exec(loginPage)?.[1] ?? '';
    const signedIn = await browser.post(`${base}/oauth2/login`, {
      form: { username: customer.user.email, password: TEST_PASSWORD, _csrf: csrf },
    });
    expect(signedIn.status()).toBe(302);

    const toConsent = await browser.get(signedIn.headers().location, { headers: { Accept: 'text/html' } });
    const consentLocation = toConsent.headers().location;
    expect(consentLocation).toContain('/oauth2/consent');
    const state = query(consentLocation).get('state')!;
    const consentPage = await (await browser.get(consentLocation)).text();
    expect(consentPage).toContain('Allow E2E MCP client?');

    const allowed = await browser.post(`${base}/oauth2/authorize`, {
      form: { client_id: clientId, state, scope: 'mcp', decision: 'allow' },
    });
    const callback = query(allowed.headers().location);
    expect(callback.get('state')).toBe('e2e-state');

    // 5. Code + verifier → tokens
    const tokens = await (await browser.post(server.token_endpoint, {
      form: { grant_type: 'authorization_code', code: callback.get('code')!, redirect_uri: redirectUri, client_id: clientId, code_verifier: verifier },
    })).json();
    expect(tokens.refresh_token).toBeTruthy();

    // 6. Tools, as the signed-in customer
    const tools = await rpc(browser, tokens.access_token, 2, 'tools/list');
    expect(tools.tools.map((tool: { name: string }) => tool.name)).toEqual(
      expect.arrayContaining(['track_parcel', 'estimate_fee', 'my_parcels', 'my_orders', 'search_help_articles']),
    );
    const estimate = await rpc(browser, tokens.access_token, 3, 'tools/call', {
      name: 'estimate_fee', arguments: { pickupZone: 'Colombo South', dropoffZone: 'Kandy', weightKg: 2, size: 'SMALL' },
    });
    expect(estimate.isError).toBeFalsy();
    expect(estimate.content[0].text).toContain('"currency":"LKR"');

    // 7. Refresh rotates: the old refresh token no longer works
    const refreshed = await browser.post(server.token_endpoint, {
      form: { grant_type: 'refresh_token', refresh_token: tokens.refresh_token, client_id: clientId },
    });
    expect(refreshed.status()).toBe(200);
    const reused = await browser.post(server.token_endpoint, {
      form: { grant_type: 'refresh_token', refresh_token: tokens.refresh_token, client_id: clientId },
    });
    expect(reused.status()).toBe(400);
  } finally {
    await browser.dispose();
  }
});
