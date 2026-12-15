import { NextRequest, NextResponse } from 'next/server';
import { S3Client, DeleteObjectCommand } from '@aws-sdk/client-s3';
import { verifySupabaseUser } from '@/lib/supabase-auth';
import { createServerClient } from '@/lib/supabase-server';

const s3 = new S3Client({
  region: process.env.AWS_REGION ?? 'us-west-1',
  credentials: {
    accessKeyId: process.env.AWS_ACCESS_KEY_ID ?? '',
    secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY ?? '',
  },
});

const BUCKET = process.env.AWS_S3_BUCKET ?? 'herbal-herb-images';

// Registers an uploaded recipe image. recipe_images only allows public SELECT under RLS, so the row
// must be written here with the service role (a browser-side insert is silently rejected).
export async function POST(req: NextRequest, { params }: { params: Promise<{ recipeId: string }> }) {
  const origin = req.headers.get('origin') ?? '';
  const host = req.headers.get('host') ?? '';
  if (origin && !origin.includes(host)) {
    return NextResponse.json({ error: 'Forbidden' }, { status: 403 });
  }

  const user = await verifySupabaseUser(req);
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const { recipeId } = await params;
  const { imageKey } = await req.json();

  if (!imageKey || !imageKey.startsWith(`recipe-images/${recipeId}/`)) {
    return NextResponse.json({ error: 'Invalid imageKey' }, { status: 400 });
  }

  const db = createServerClient();
  const { data: prev } = await db.from('recipe_images').select('image_key').eq('recipe_id', recipeId).maybeSingle();

  // One image per recipe (recipe_id is unique): replace any previous row
  const { error } = await db
    .from('recipe_images')
    .upsert({ recipe_id: Number(recipeId), image_key: imageKey, created_at: new Date().toISOString() }, { onConflict: 'recipe_id' });
  if (error) return NextResponse.json({ error: error.message }, { status: 500 });

  if (prev?.image_key && prev.image_key !== imageKey && prev.image_key.startsWith(`recipe-images/${recipeId}/`)) {
    try {
      await s3.send(new DeleteObjectCommand({ Bucket: BUCKET, Key: prev.image_key }));
    } catch (err) {
      console.error('[recipe-image] failed to delete replaced image:', err);
    }
  }

  return NextResponse.json({ success: true });
}
