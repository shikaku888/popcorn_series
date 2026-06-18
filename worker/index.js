/**
 * Cloudflare Worker - Telegram Video Proxy
 *
 * This worker acts as a proxy between the app and Telegram's CDN.
 * It hides the bot token from users while allowing video streaming.
 *
 * How it works:
 * 1. App sends request: /play/<file_id>
 * 2. Worker fetches file path from Telegram API
 * 3. Worker redirects to Telegram CDN (no bandwidth cost)
 *
 * Deploy:
 *   npm install -g wrangler
 *   wrangler deploy
 *
 * Environment variables (set in Cloudflare Dashboard):
 *   BOT_TOKEN - Your Telegram Bot token
 *   ALLOWED_CHANNELS - Comma-separated list of allowed channel IDs (optional)
 */

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const path = url.pathname;

    // CORS headers for mobile app
    const corsHeaders = {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
      'Access-Control-Allow-Headers': '*',
    };

    // Handle preflight
    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: corsHeaders });
    }

    // Route handling
    if (path === '/') {
      return new Response(
        JSON.stringify({
          status: 'ok',
          name: 'Popcorn Series Proxy',
          version: '1.0',
        }),
        {
          headers: {
            'Content-Type': 'application/json',
            ...corsHeaders,
          },
        }
      );
    }

    // /play/<file_id> - Stream video
    if (path.startsWith('/play/')) {
      const fileId = path.replace('/play/', '');
      if (!fileId) {
        return new Response('Missing file_id', {
          status: 400,
          headers: corsHeaders,
        });
      }

      try {
        // Get file path from Telegram
        const getFileUrl = `https://api.telegram.org/bot${env.BOT_TOKEN}/getFile?file_id=${encodeURIComponent(fileId)}`;
        const tgResponse = await fetch(getFileUrl);
        const tgData = await tgResponse.json();

        if (!tgData.ok || !tgData.result?.file_path) {
          return new Response('File not found on Telegram', {
            status: 404,
            headers: corsHeaders,
          });
        }

        const filePath = tgData.result.file_path;
        const downloadUrl = `https://api.telegram.org/file/bot${env.BOT_TOKEN}/${filePath}`;

        // Redirect directly to Telegram CDN (zero bandwidth cost for us)
        return Response.redirect(downloadUrl, 302);
      } catch (e) {
        return new Response(`Proxy error: ${e.message}`, {
          status: 500,
          headers: corsHeaders,
        });
      }
    }

    // /health - Health check
    if (path === '/health') {
      return new Response(
        JSON.stringify({ status: 'healthy', timestamp: Date.now() }),
        {
          headers: {
            'Content-Type': 'application/json',
            ...corsHeaders,
          },
        }
      );
    }

    return new Response('Not found', {
      status: 404,
      headers: corsHeaders,
    });
  },
};
