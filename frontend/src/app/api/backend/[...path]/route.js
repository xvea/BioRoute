import { NextResponse } from 'next/server';

const BACKEND_API_URL = process.env.BACKEND_API_URL || 'http://localhost:4000/api/v1';

async function proxyRequest(request, context) {
  const { path } = await context.params;
  const search = request.nextUrl.search || '';
  const targetUrl = `${BACKEND_API_URL}/${path.join('/')}${search}`;

  const token = request.cookies.get('token')?.value;
  const headers = {
    'Content-Type': 'application/json',
  };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const init = {
    method: request.method,
    headers,
    cache: 'no-store',
  };

  if (!['GET', 'HEAD'].includes(request.method)) {
    const bodyText = await request.text();
    if (bodyText) {
      init.body = bodyText;
    }
  }

  try {
    const backendRes = await fetch(targetUrl, init);
    const data = await backendRes.json().catch(() => ({}));
    return NextResponse.json(data, { status: backendRes.status });
  } catch {
    return NextResponse.json(
      { ok: false, message: 'Tidak dapat terhubung ke server backend.' },
      { status: 502 }
    );
  }
}

export const GET = proxyRequest;
export const POST = proxyRequest;
export const PUT = proxyRequest;
export const PATCH = proxyRequest;
export const DELETE = proxyRequest;
