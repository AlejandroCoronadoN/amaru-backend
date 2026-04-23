from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

from apps.public.domain import PublicPsychologistDetail, PublicPsychologistSummary
from apps.public.service import PublicPsychologistService
from apps.shared.domain import Response, ResponseMulti
from infrastructure.database import atomic
from infrastructure.database.deps import get_session


async def psychologist_list(
    session: AsyncSession = Depends(get_session),
) -> ResponseMulti[PublicPsychologistSummary]:
    """List all psychologists with public profiles."""
    async with atomic(session):
        service = PublicPsychologistService(session)
        psychologists = await service.get_psychologist_list()
    return ResponseMulti(
        result=psychologists,
        count=len(psychologists),
    )


async def psychologist_detail(
    slug: str,
    session: AsyncSession = Depends(get_session),
) -> Response[PublicPsychologistDetail]:
    """Get a single psychologist's public profile."""
    async with atomic(session):
        service = PublicPsychologistService(session)
        psychologist = await service.get_psychologist_by_slug(slug)
    return Response(result=psychologist)
