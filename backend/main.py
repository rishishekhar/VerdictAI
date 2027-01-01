from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI, Depends, HTTPException
from database import close_database, get_session
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from model.claim import ClaimsValidationResponse
from model.claim_record import ClaimRecord
from schema.claim import ClaimInput


@asynccontextmanager
async def lifespan(_: FastAPI) -> AsyncGenerator[None, None]:
    yield
    await close_database()


app = FastAPI(lifespan=lifespan)

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/ready")
def ready():
    return {"status": "ready"}

@app.post("/claims", response_model=ClaimsValidationResponse)
async def submit_claim(
    claim: ClaimInput,
    session: AsyncSession = Depends(get_session),
) -> ClaimsValidationResponse:
    record = ClaimRecord(
        claim_id=claim.claim_id,
        policy_id=claim.policy_id,
        received_at=claim.received_at,
        named_insured=claim.named_insured,
        status="validated",
        payload=claim.model_dump(mode="json"),
    )
    session.add(record)

    try:
        await session.commit()
    except IntegrityError as exc:
        await session.rollback()
        if getattr(exc.orig, "sqlstate", None) == "23505":
            raise HTTPException(
                status_code=409,
                detail=f"Claim '{claim.claim_id}' already exists",
            ) from exc
        raise

    return ClaimsValidationResponse(claim_id=claim.claim_id)

@app.get("/claims/{claim_id}")
async def get_claim(
    claim_id: str,
    session: AsyncSession = Depends(get_session),
):
    record = await session.get(ClaimRecord, claim_id)

    if record is None:
        raise HTTPException(status_code=404, detail="Claim not Found")

    return {
        "claim_id": record.claim_id,
        "policy_id": record.policy_id,
        "received_at": record.received_at,
        "named_insured": record.named_insured,
        "status": record.status,
        "created_at": record.created_at,
        "payload": record.payload,
    }