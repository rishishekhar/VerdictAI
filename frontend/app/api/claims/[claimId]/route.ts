import { NextResponse } from "next/server";

type RouteContext = {
  params: Promise<{ claimId: string }>;
};

export async function GET(_request: Request, { params }: RouteContext) {
  const { claimId } = await params;
  const configuredApiBaseUrl = process.env.API_BASE_URL;
  if (!configuredApiBaseUrl) {
    return NextResponse.json(
        { detail: "Server configuration error: API_BASE_URL is required." },
        { status: 500 },
    );
  }
  const apiBaseUrl = configuredApiBaseUrl.replace(/\/+$/, "");

  try {
    const response = await fetch(
      `${apiBaseUrl}/claims/${encodeURIComponent(claimId)}`,
      { cache: "no-store" },
    );

    const body = await response.text();

    return new Response(body, {
      status: response.status,
      headers: {
        "Content-Type":
          response.headers.get("Content-Type") ?? "application/json",
      },
    });
  } catch (error) {
    if (error instanceof TypeError) {
      return NextResponse.json(
        { detail: "Could not connect to the claims API. Is the backend running?" },
        { status: 502 },
      );
    }

    throw error;
  }
}