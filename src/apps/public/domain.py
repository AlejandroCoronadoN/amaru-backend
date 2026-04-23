import uuid
from datetime import datetime

from pydantic import BaseModel, Field


class PublicPsychologistSummary(BaseModel):
    """Public-safe psychologist summary for directory listings."""

    id: uuid.UUID
    slug: str
    first_name: str
    last_name: str
    workspace_name: str
    applet_count: int = 0
    created_at: datetime | None = None

    # Profile fields (populated from seed metadata or defaults)
    specialization: str = ""
    bio: str = ""
    rating: float = 0.0
    session_price: int = 0
    photo_url: str = ""


class PublicPsychologistDetail(PublicPsychologistSummary):
    """Extended psychologist profile for individual profile pages."""

    education: str = ""
    certifications: list[str] = Field(default_factory=list)
    experience_years: int = 0
    languages: list[str] = Field(default_factory=lambda: ["Español"])
    location: str = ""
    therapy_approaches: list[str] = Field(default_factory=list)
    topics: list[str] = Field(default_factory=list)
