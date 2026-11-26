import { NextRequest } from 'next/server';
import { getPublicFreelancerProfile, updateStudentProfile } from '@/services/profile.service';
import { ProfileUpdateSchema } from '@/lib/validations/schemas';
import { successResponse, errorResponse } from '@/lib/api-response';

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> }
) {
  const routeParams = await params;
  try {
    const profile = await getPublicFreelancerProfile(routeParams.id);
    if (!profile) {
      return errorResponse('Student profile not found', 404);
    }
    return successResponse({ profile });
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
    const body = await req.json();
    const validated = ProfileUpdateSchema.safeParse(body);
    if (!validated.success) {
      return errorResponse('Validation failed', 400, validated.error.format());
    }

    const updated = await updateStudentProfile(routeParams.id, validated.data);
    return successResponse({ profile: updated });
  } catch (err: any) {
    return errorResponse(err.message, 500);
  }
}
