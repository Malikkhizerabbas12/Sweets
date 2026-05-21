// backend/supabase.js - Supabase client helper
// Load environment variables from .env in development (if present)
try { require('dotenv').config(); } catch (e) { /* dotenv optional */ }
const { createClient } = require('@supabase/supabase-js');

const SUPABASE_URL = process.env.SUPABASE_URL || '';
const SUPABASE_KEY = process.env.SUPABASE_SERVICE_ROLE || process.env.SUPABASE_KEY || '';

if (!SUPABASE_URL || !SUPABASE_KEY) {
  console.warn('Supabase not configured: set SUPABASE_URL and SUPABASE_SERVICE_ROLE (or SUPABASE_KEY)');
}

let supabase = null;
function looksLikeValidUrl(u) {
  if (!u || typeof u !== 'string') return false;
  // simple check: must start with http(s) and not contain angle brackets
  if (!/^https?:\/\//i.test(u)) return false;
  if (/[<>]/.test(u)) return false;
  return true;
}

if (looksLikeValidUrl(SUPABASE_URL) && SUPABASE_KEY) {
  try {
    supabase = createClient(SUPABASE_URL, SUPABASE_KEY, {
      auth: { persistSession: false }
    });
    supabase.isConfigured = true;
  } catch (e) {
    console.warn('Supabase client init failed:', e.message || e);
    supabase = null;
  }
} else {
  // graceful fallback: provide minimal storage API that returns errors if used
  supabase = {
    isConfigured: false,
    storage: {
      from: () => ({
        upload: async () => ({ error: new Error('Supabase not configured') }),
        getPublicUrl: () => ({ publicURL: '' })
      })
    }
  };
}

module.exports = supabase;
