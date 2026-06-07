<?php

declare(strict_types=1);

return [

    /*
    |--------------------------------------------------------------------------
    | Avatar Storage Disk
    |--------------------------------------------------------------------------
    |
    | Disk defined in config/filesystems.php. Use "avatars" for local dev
    | (public storage) or "s3" / "r2" for cloud delivery.
    |
    */
    'disk' => env('AVATAR_DISK', 'avatars'),

    /*
    |--------------------------------------------------------------------------
    | CDN Base URL (optional)
    |--------------------------------------------------------------------------
    |
    | When set, overrides the disk URL for avatar responses. Useful when
    | serving avatars through CloudFront or a custom R2 public domain.
    |
    */
    'cdn_url' => env('AVATAR_CDN_URL'),

    'max_upload_kb' => (int) env('AVATAR_MAX_UPLOAD_KB', 5120),

    'quality' => (int) env('AVATAR_WEBP_QUALITY', 85),

    'sizes' => [
        'standard' => 256,
        'high' => 512,
    ],

    'path_prefix' => 'users',

];
