from pydantic import BaseModel

from typing import Literal

class ClaimsValidationResponse(BaseModel):
    claim_id: str
    status: Literal["validated"] = "validated"