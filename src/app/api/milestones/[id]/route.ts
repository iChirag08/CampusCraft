import { NextRequest } from 'next/server';
import { updateMilestoneStatus } from '@/services/milestone.service';
import { resolveAppUserId } from '@/lib/clerk-user';
import { successResponse, errorResponse } from '@/lib/api-response';

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const routeParams = await params;
  try {
    const userId = await resolveAppUserId(req.headers.get('x-user-id'));
    if (!userId) return errorResponse('Unauthenticated', 401);
    const body = await req.json();

    if (!body.status) {
      return errorResponse('Status is required', 400);
    }

    const updated = await updateMilestoneStatus(routeParams.id, userId, body.status);
    return successResponse({ milestone: updated });
  } catch (err: any) {
    return errorResponse(err.message, 400);
  }
}
