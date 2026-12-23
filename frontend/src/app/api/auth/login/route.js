import { NextResponse } from 'next/server';

const BACKEND_API_URL = process.env.BACKEND_API_URL || 'http://localhost:4000/api/v1';

function clearCookie(response) {
  response.cookies.set({
    name: 'token',
    value: '',
    path: '/',
    maxAge: 0,
    httpOnly: true,
    sameSite: 'lax',
    secure: process.env.NODE_ENV === 'production',
  });
}

/**
 * POST /api/auth/login
 * Meneruskan autentikasi admin ke Backend NestJS (/api/v1/auth/login)
 * lalu menyimpan JWT ke httpOnly cookie "token".
 */
export async function POST(request) {
  try {
    const body = await request.json();
    const { username, email, password, action } = body ?? {};

    if (action === 'logout') {
      const response = NextResponse.json({ success: true, message: 'Sesi telah berakhir.' }, { status: 200 });
      clearCookie(response);
      return response;
    }

    const backendRes = await fetch(`${BACKEND_API_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ username, email, password }),
      cache: 'no-store',
    });

    const data = await backendRes.json().catch(() => ({}));

    if (!backendRes.ok || !data?.token) {
      return NextResponse.json(
        {
          success: false,
          message: data?.message || 'Kredensial tidak valid.',
        },
        { status: backendRes.status || 401 }
      );
    }

    if (data?.user?.role !== 'REGIONAL_ADMIN') {
      return NextResponse.json(
        {
          success: false,
          message: 'Akses ditolak. Halaman ini khusus untuk Administrator.',
        },
        { status: 403 }
      );
    }

    const response = NextResponse.json(
      {
        success: true,
        message: data.message || 'Otentikasi berhasil. Selamat datang di BioRoute Admin.',
        token: data.token,
        user: data.user,
      },
      { status: 200 }
    );

    response.cookies.set({
      name: 'token',
      value: data.token,
      httpOnly: true,
      path: '/',
      maxAge: 60 * 60 * 24, // 24 hours
      sameSite: 'lax',
      secure: process.env.NODE_ENV === 'production',
    });

    return response;
  } catch {
    return NextResponse.json(
      {
        success: false,
        message: 'Tidak dapat terhubung ke server otentikasi backend.',
      },
      { status: 502 }
    );
  }
}

/**
 * DELETE /api/auth/login
 * Menghapus cookie sesi "token".
 */
export async function DELETE() {
  const response = NextResponse.json(
    {
      success: true,
      message: 'Sesi telah berakhir dan cookie berhasil dibersihkan.',
    },
    { status: 200 }
  );
  clearCookie(response);
  return response;
}
