"""BudgetHero OCR service (stub).

Stateless on purpose: no database, no storage credentials, no auth. Only the Next.js app calls it,
over the internal compose network, and it decides what to do with the answer.

Phase 9 will add: OpenCV preprocessing -> Tesseract (fra+eng) -> regex parser (total / date / merchant).
"""

from fastapi import FastAPI, File, HTTPException, UploadFile

app = FastAPI(title="BudgetHero OCR", version="0.1.0")

MAX_BYTES = 10 * 1024 * 1024
ALLOWED_TYPES = {"image/jpeg", "image/png", "image/webp"}


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.post("/extract")
async def extract(file: UploadFile = File(...)) -> dict:
    if file.content_type not in ALLOWED_TYPES:
        raise HTTPException(status_code=415, detail="Only JPEG, PNG or WebP images are accepted")

    data = await file.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise HTTPException(status_code=413, detail="Image larger than 10 MB")

    # TODO(phase 9): run OCR on `data`. The shape below is the contract the web app codes against.
    return {
        "status": "not_implemented",
        "merchant": None,
        "total_millimes": None,
        "date": None,
        "confidence": 0.0,
        "raw_text": "",
    }
