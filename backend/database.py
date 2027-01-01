import os

from collections.abc import AsyncIterator
from pathlib import Path

from azure.core.credentials_async import AsyncTokenCredential
from azure.identity.aio import WorkloadIdentityCredential
from dotenv import load_dotenv
from psycopg import AsyncConnection
from sqlalchemy import URL
from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.orm import DeclarativeBase

load_dotenv(Path(__file__).resolve().parents[1] / ".env")

POSTGRES_TOKEN_SCOPE = "https://ossrdbms-aad.database.windows.net/.default"
POSTGRES_HOST = os.environ["POSTGRES_HOST"]
POSTGRES_PORT = int(os.environ["POSTGRES_PORT"])
POSTGRES_USER = os.environ["POSTGRES_USER"]
POSTGRES_DB = os.environ["POSTGRES_DB"]
use_workload_identity = bool(os.getenv("AZURE_FEDERATED_TOKEN_FILE"))
postgres_password = os.getenv("POSTGRES_PASSWORD")

if not use_workload_identity and not postgres_password:
    raise RuntimeError(
        "Set POSTGRES_PASSWORD for local authentication or configure "
        "Azure Workload Identity."
    )

database_url = URL.create(
    "postgresql+psycopg",
    username=POSTGRES_USER,
    password=None if use_workload_identity else postgres_password,
    host=POSTGRES_HOST,
    port=POSTGRES_PORT,
    database=POSTGRES_DB,
)

workload_identity_credential: WorkloadIdentityCredential | None = None


async def _connect_with_access_token(
    credential: AsyncTokenCredential,
    *,
    host: str,
    port: int,
    database: str,
    username: str,
) -> AsyncConnection:
    access_token = await credential.get_token(POSTGRES_TOKEN_SCOPE)
    return await AsyncConnection.connect(
        host=host,
        port=port,
        dbname=database,
        user=username,
        password=access_token.token,
        sslmode="require",
    )


if use_workload_identity:
    credential = WorkloadIdentityCredential()
    workload_identity_credential = credential

    async def connect_with_workload_identity() -> AsyncConnection:
        return await _connect_with_access_token(
            credential,
            host=POSTGRES_HOST,
            port=POSTGRES_PORT,
            database=POSTGRES_DB,
            username=POSTGRES_USER,
        )

    engine = create_async_engine(
        database_url,
        async_creator=connect_with_workload_identity,
        pool_pre_ping=True,
    )
else:
    engine = create_async_engine(database_url, pool_pre_ping=True)

SessionLocal = async_sessionmaker(engine, expire_on_commit=False)


async def close_database() -> None:
    await engine.dispose()
    if workload_identity_credential is not None:
        await workload_identity_credential.close()


class Base(DeclarativeBase):
    pass


async def get_session() -> AsyncIterator[AsyncSession]:
    async with SessionLocal() as session:
        yield session