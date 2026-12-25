from datetime import datetime, date
from typing import Literal
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field

class StrictModel(BaseModel):
    model_config = ConfigDict(extra="forbid")

class Contact(StrictModel):
    email: str | None = None
    phone: str | None = None

class PolicyPeriod(StrictModel):
    start_date: date
    end_date: date

class Coverage(StrictModel):
    type: Literal["liability", "collision", "comprehensive", "other"]
    limit: Decimal = Field(ge=0)
    deductible: Decimal = Field(ge=0)

class Incident(StrictModel):
    reported_date: date
    reported_time: str | None = None
    location: str
    type: Literal["single_vehicle_collision", "multi_vehicle_collision", "other"]
    narrative: str

class Party(StrictModel):
    party_id: str
    role: Literal["insured_driver", "other_driver", "passenger", "witness"]
    name: str
    injury_reported: Literal["yes", "no", "unknown"]

class Vehicle(StrictModel):
    vehicle_id: str
    owner: str
    description: str
    damage: str
    drivable: Literal["yes", "no", "unknown"]

class ReportedAmount(StrictModel):
    category: Literal["vehicle_repair", "towing", "temporary_transportation", "other"]
    amount: Decimal = Field(ge=0)
    currency: str = "USD"
    evidence_id: str | None = None

class DocumentRef(StrictModel):
    document_id: str
    path: str | None = None
    status: Literal["available", "not_submitted", "unknown"]

class ClaimInput(StrictModel):
    claim_id: str
    policy_id: str
    received_at: datetime
    named_insured: str
    contact: Contact
    policy_period: PolicyPeriod
    reported_coverages: list[Coverage]
    incident: Incident
    parties: list[Party]
    vehicles: list[Vehicle]
    reported_amounts: list[ReportedAmount]
    documents: list[DocumentRef]

class ClaimsDataset(StrictModel):
    dataset_id: str
    synthetic_only: Literal[True]
    currency: str
    claims: list[ClaimInput]