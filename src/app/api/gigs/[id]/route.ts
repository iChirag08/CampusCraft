import { NextRequest } from 'next/server';
import { getGigById, updateGigStatus } from '@/services/gig.service';
import prisma from '@/lib/prisma';
import { resolveAppUserId } from '@/lib/clerk-user';
import { successResponse, errorResponse } from '@/lib/api-response';

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const routeParams = await params;
  try {
    const gig = await getGigById(routeParams.id);
    if (!gig) {
      return errorResponse('Gig not found', 404);
    }
    return successResponse({ gig });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}

export async function PATCH(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const routeParams = await params;
  try {
    const clientId = await resolveAppUserId(req.headers.get('x-user-id'));
    if (!clientId) return errorResponse('Unauthenticated', 401);
    const body = await req.json();

    if (!body.status) {
      return errorResponse('Status is required', 400);
    }

    const updated = await updateGigStatus(routeParams.id, clientId, body.status);
    return successResponse({ gig: updated });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const routeParams = await params;
  try {
    const clientId = await resolveAppUserId(req.headers.get('x-user-id'));
    if (!clientId) return errorResponse('Unauthenticated', 401);
    const gig = await prisma.gig.findUnique({ where: { id: routeParams.id } });

    if (!gig) return errorResponse('Gig not found', 404);
    if (gig.clientId !== clientId) return errorResponse('Unauthorized', 403);

    await prisma.gig.delete({ where: { id: routeParams.id } });
    return successResponse({ deleted: true });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}
