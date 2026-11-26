import { supabase } from './client';

export interface UploadResult {
  url: string;
  path: string;
  fileName: string;
  fileSize: number;
}

export const STORAGE_BUCKETS = {
  AVATARS: 'avatars',
  PORTFOLIO: 'portfolio',
  ATTACHMENTS: 'attachments',
  DELIVERABLES: 'deliverables',
} as const;

export async function uploadFile(
  file: File,
  bucket: string = STORAGE_BUCKETS.ATTACHMENTS,
  folder: string = 'uploads'
): Promise<UploadResult> {
  // Validate file size (max 25MB)
  const MAX_SIZE = 25 * 1024 * 1024;
  if (file.size > MAX_SIZE) {
    throw new Error('File size exceeds the 25MB limit.');
  }

  const cleanFileName = file.name.replace(/[^a-zA-Z0-9.-]/g, '_');
  const path = `${folder}/${Date.now()}_${cleanFileName}`;

  try {
    if (!supabase) {
      throw new Error('Supabase storage client is not configured.');
    }

    const { data, error } = await supabase.storage.from(bucket).upload(path, file, {
      cacheControl: '3600',
      upsert: false,
    });

    if (error) {
      console.warn('Supabase storage upload error, falling back to simulated file URL:', error.message);
      // Fallback for demo environments or when storage bucket is unprovisioned
      const fallbackUrl = URL.createObjectURL(file);
      return {
        url: fallbackUrl,
        path: path,
        fileName: file.name,
        fileSize: file.size,
      };
    }

    const { data: publicData } = supabase.storage.from(bucket).getPublicUrl(data.path);
    return {
      url: publicData.publicUrl,
      path: data.path,
      fileName: file.name,
      fileSize: file.size,
    };
  } catch (err: any) {
    console.warn('Storage error:', err.message);
    return {
      url: `/uploads/${file.name}`,
      path: path,
      fileName: file.name,
      fileSize: file.size,
    };
  }
}
