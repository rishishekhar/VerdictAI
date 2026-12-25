export type ClaimRecord = {
    claim_id: string;
    policy_id: string;
    received_at: string;
    named_insured: string;
    status: string;
    created_at: string;
    payload: Record<string, unknown>;
};