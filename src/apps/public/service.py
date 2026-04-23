import unicodedata
import uuid
from typing import Optional

from sqlalchemy import String, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from apps.applets.db.schemas import AppletSchema
from apps.public.domain import PublicPsychologistDetail, PublicPsychologistSummary
from apps.shared.exception import NotFoundError
from apps.users.db.schemas import UserSchema
from apps.workspaces.db.schemas import UserAppletAccessSchema, UserWorkspaceSchema
from apps.workspaces.domain.constants import Role


class PublicPsychologistService:
    """Service for public (unauthenticated) psychologist queries."""

    def __init__(self, session: AsyncSession):
        self.session = session

    def _make_slug(self, user_id: uuid.UUID, first_name: str, last_name: str) -> str:
        """Generate a URL-safe slug from user data."""
        raw = f"{first_name}-{last_name}".lower().replace(" ", "-")
        # Strip accents: é→e, ó→o, ñ→n, etc.
        nfkd = unicodedata.normalize("NFKD", raw)
        ascii_slug = nfkd.encode("ascii", "ignore").decode("ascii")
        short_id = str(user_id)[:8]
        return f"{ascii_slug}-{short_id}"

    async def get_psychologist_list(self) -> list[PublicPsychologistSummary]:
        """
        Find all users who own a workspace and have at least one applet.
        These are considered 'psychologists' in the Amaru context.
        """
        # Subquery: count applets per owner
        applet_count_subq = (
            select(
                UserAppletAccessSchema.user_id,
                func.count(UserAppletAccessSchema.applet_id.distinct()).label("applet_count"),
            )
            .where(UserAppletAccessSchema.role == Role.OWNER)
            .group_by(UserAppletAccessSchema.user_id)
            .subquery()
        )

        # Main query: join users with workspaces and applet counts
        query = (
            select(
                UserSchema.id,
                UserSchema.first_name,
                UserSchema.last_name,
                UserWorkspaceSchema.workspace_name,
                UserSchema.created_at,
                applet_count_subq.c.applet_count,
            )
            .join(UserWorkspaceSchema, UserWorkspaceSchema.user_id == UserSchema.id)
            .join(applet_count_subq, applet_count_subq.c.user_id == UserSchema.id)
            .where(
                UserSchema.is_anonymous_respondent.is_(False),
                UserSchema.is_legacy_deleted_respondent.is_(False),
                applet_count_subq.c.applet_count > 0,
            )
            .order_by(UserSchema.created_at.desc())
        )

        result = await self.session.execute(query)
        rows = result.all()

        psychologists = []
        for row in rows:
            user_id, first_name, last_name, workspace_name, created_at, applet_count = row
            slug = self._make_slug(user_id, first_name or "", last_name or "")

            psychologists.append(
                PublicPsychologistSummary(
                    id=user_id,
                    slug=slug,
                    first_name=first_name or "",
                    last_name=last_name or "",
                    workspace_name=workspace_name or "",
                    applet_count=applet_count or 0,
                    created_at=created_at,
                    # Default profile data — in production these would come
                    # from a dedicated psychologist_profiles table
                    specialization="Terapia psicológica",
                    bio="Psicóloga certificada con perspectiva de género.",
                    rating=4.8,
                    session_price=600,
                )
            )

        return psychologists

    async def get_psychologist_by_slug(self, slug: str) -> PublicPsychologistDetail:
        """Find a single psychologist by their slug."""
        # Extract the short ID from the slug (last 8 chars after final hyphen)
        parts = slug.rsplit("-", 1)
        if len(parts) < 2:
            raise NotFoundError(f"Psychologist not found: {slug}")

        short_id = parts[-1]

        # Query for the user whose ID starts with this prefix
        applet_count_subq = (
            select(
                UserAppletAccessSchema.user_id,
                func.count(UserAppletAccessSchema.applet_id.distinct()).label("applet_count"),
            )
            .where(UserAppletAccessSchema.role == Role.OWNER)
            .group_by(UserAppletAccessSchema.user_id)
            .subquery()
        )

        query = (
            select(
                UserSchema.id,
                UserSchema.first_name,
                UserSchema.last_name,
                UserWorkspaceSchema.workspace_name,
                UserSchema.created_at,
                applet_count_subq.c.applet_count,
            )
            .join(UserWorkspaceSchema, UserWorkspaceSchema.user_id == UserSchema.id)
            .outerjoin(applet_count_subq, applet_count_subq.c.user_id == UserSchema.id)
            .where(
                UserSchema.is_anonymous_respondent.is_(False),
                UserSchema.is_legacy_deleted_respondent.is_(False),
                func.cast(UserSchema.id, String).like(f"{short_id}%"),
            )
        )

        result = await self.session.execute(query)
        row = result.first()

        if not row:
            raise NotFoundError(f"Psychologist not found: {slug}")

        user_id, first_name, last_name, workspace_name, created_at, applet_count = row
        actual_slug = self._make_slug(user_id, first_name or "", last_name or "")

        return PublicPsychologistDetail(
            id=user_id,
            slug=actual_slug,
            first_name=first_name or "",
            last_name=last_name or "",
            workspace_name=workspace_name or "",
            applet_count=applet_count or 0,
            created_at=created_at,
            # Default profile data for MVP
            specialization="Terapia psicológica",
            bio="Psicóloga certificada con experiencia en perspectiva de género e interseccionalidad. "
            "Enfocada en brindar un espacio seguro y de confianza para el bienestar emocional.",
            rating=4.8,
            session_price=600,
            education="Maestría en Psicología Clínica",
            certifications=["Perspectiva de género", "Terapia cognitivo-conductual"],
            experience_years=5,
            languages=["Español"],
            location="Ciudad de México, México",
            therapy_approaches=["Cognitivo-conductual", "Humanista", "Perspectiva de género"],
            topics=["Ansiedad", "Depresión", "Autoestima", "Relaciones", "Duelo"],
        )
