import { NextRequest } from 'next/server';
import { getUserNotifications, markAllNotificationsRead } from '@/services/notification.service';
import { resolveAppUserId } from '@/lib/clerk-user';
import { successResponse, errorResponse } from '@/lib/api-response';

export async function GET(req: NextRequest) {
  try {
    const userId = await resolveAppUserId(req.headers.get('x-user-id') || req.nextUrl.searchParams.get('userId'));
    if (!userId) return errorResponse('Unauthenticated', 401);
    const notifications = await getUserNotifications(userId);
    return successResponse({ notifications });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}

export async function PATCH(req: NextRequest) {
  try {
    const userId = await resolveAppUserId(req.headers.get('x-user-id'));
    if (!userId) return errorResponse('Unauthenticated', 401);
    await markAllNotificationsRead(userId);
    return successResponse({ message: 'All notifications marked as read' });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}
