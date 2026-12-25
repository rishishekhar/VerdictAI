import asyncio
import os
import sys
from pathlib import Path

from dotenv import load_dotenv
import uvicorn

load_dotenv(Path(__file__).resolve().parents[1] / ".env")

async def serve() -> None:
    server = uvicorn.Server(
        uvicorn.Config(
            "main:app",
            host=os.environ["BACKEND_HOST"],
            port=int(os.environ["BACKEND_PORT"]),
        )
    )
    await server.serve()


if __name__ == "__main__":
    if sys.platform == "win32":
        with asyncio.Runner(loop_factory=asyncio.SelectorEventLoop) as runner:
            runner.run(serve())
    else:
        asyncio.run(serve())