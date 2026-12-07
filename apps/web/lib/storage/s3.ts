import { HeadBucketCommand, S3Client } from "@aws-sdk/client-s3";
import { getEnv } from "@/lib/env";

let client: S3Client | undefined;

/**
 * S3 client for RustFS (or any S3-compatible store: swap the env vars, not the code).
 * The put/get/delete + SHA-256 receipt helpers arrive in phase 6.
 */
export function getS3(): S3Client {
  if (!client) {
    const env = getEnv();
    client = new S3Client({
      endpoint: env.S3_ENDPOINT,
      region: env.S3_REGION,
      credentials: { accessKeyId: env.S3_ACCESS_KEY, secretAccessKey: env.S3_SECRET_KEY },
      forcePathStyle: true, // http://host:9000/<bucket>/<key>, required by most self-hosted stores
      // Recent SDK versions add checksums by default, which some S3-compatible servers reject.
      requestChecksumCalculation: "WHEN_REQUIRED",
      responseChecksumValidation: "WHEN_REQUIRED",
    });
  }
  return client;
}

/** Resolves if the receipts bucket exists and the credentials work; throws otherwise. */
export async function checkBucket(): Promise<void> {
  await getS3().send(new HeadBucketCommand({ Bucket: getEnv().S3_BUCKET }));
}
