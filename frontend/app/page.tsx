"use client";

import { useState } from "react";
import type { SubmitEvent } from "react";

type ClaimRecord = {
  claim_id: string;
  policy_id: string;
  received_at: string;
  named_insured: string;
  status: string;
  created_at: string;
  payload: Record<string, unknown>;
};

export default function Home() {
  const [claimId, setClaimId] = useState("CLM-DEMO-001");
  const [claim, setClaim] = useState<ClaimRecord | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  async function handleSubmit(event: SubmitEvent<HTMLFormElement>) {
    event.preventDefault();

    const id = claimId.trim();
    if (!id) return;

    setLoading(true);
    setError("");
    setClaim(null);

    try {
      const response = await fetch(
        `/api/claims/${encodeURIComponent(id)}`,
        { cache: "no-store" },
      );
      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.detail ?? `Request failed (${response.status})`);
      }

      setClaim(result as ClaimRecord);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not load the claim.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="min-h-screen bg-zinc-100 px-4 py-10 text-zinc-900">
      <section className="mx-auto max-w-3xl space-y-6">
        <header>
          <h1 className="text-3xl font-bold">VerdictAI Claims</h1>
          <p className="mt-2 text-zinc-600">Look up a saved claim by claim ID.</p>
        </header>

        <form
          onSubmit={handleSubmit}
          className="flex flex-col gap-3 rounded-xl bg-white p-5 shadow-sm sm:flex-row"
        >
          <label className="sr-only" htmlFor="claimId">Claim ID</label>
          <input
            id="claimId"
            value={claimId}
            onChange={(event) => setClaimId(event.target.value)}
            placeholder="Enter a claim ID"
            className="min-w-0 flex-1 rounded-lg border border-zinc-300 px-4 py-3"
            required
          />
          <button
            type="submit"
            disabled={loading}
            className="rounded-lg bg-blue-700 px-5 py-3 font-medium text-white hover:bg-blue-800 disabled:opacity-60"
          >
            {loading ? "Loading..." : "Get claim"}
          </button>
        </form>

        {error && (
          <p role="alert" className="rounded-lg bg-red-50 p-4 text-red-700">
            {error}
          </p>
        )}

        {claim && (
          <section className="space-y-5 rounded-xl bg-white p-5 shadow-sm">
            <div>
              <h2 className="text-xl font-semibold">{claim.claim_id}</h2>
              <p className="text-zinc-600">Status: {claim.status}</p>
            </div>

            <dl className="grid gap-4 sm:grid-cols-2">
              <div>
                <dt className="text-sm text-zinc-500">Named insured</dt>
                <dd>{claim.named_insured}</dd>
              </div>
              <div>
                <dt className="text-sm text-zinc-500">Policy ID</dt>
                <dd>{claim.policy_id}</dd>
              </div>
              <div>
                <dt className="text-sm text-zinc-500">Received</dt>
                <dd>{claim.received_at}</dd>
              </div>
              <div>
                <dt className="text-sm text-zinc-500">Saved</dt>
                <dd>{claim.created_at}</dd>
              </div>
            </dl>

            <div>
              <h3 className="mb-2 font-semibold">Claim payload</h3>
              <pre className="overflow-x-auto rounded-lg bg-zinc-950 p-4 text-sm text-zinc-100">
                {JSON.stringify(claim.payload, null, 2)}
              </pre>
            </div>
          </section>
        )}
      </section>
    </main>
  );
}