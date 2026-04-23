from fastapi.routing import APIRouter
from starlette import status

from apps.public.api import psychologist_detail, psychologist_list
from apps.public.domain import PublicPsychologistDetail, PublicPsychologistSummary
from apps.shared.domain import Response, ResponseMulti
from apps.shared.domain.response import DEFAULT_OPENAPI_RESPONSE

router = APIRouter(prefix="/public", tags=["Public"])

router.get(
    "/psychologists",
    status_code=status.HTTP_200_OK,
    response_model=ResponseMulti[PublicPsychologistSummary],
    responses={
        status.HTTP_200_OK: {"model": ResponseMulti[PublicPsychologistSummary]},
        **DEFAULT_OPENAPI_RESPONSE,
    },
)(psychologist_list)

router.get(
    "/psychologists/{slug}",
    status_code=status.HTTP_200_OK,
    response_model=Response[PublicPsychologistDetail],
    responses={
        status.HTTP_200_OK: {"model": Response[PublicPsychologistDetail]},
        **DEFAULT_OPENAPI_RESPONSE,
    },
)(psychologist_detail)
