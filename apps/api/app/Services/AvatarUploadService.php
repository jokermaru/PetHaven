<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\User;
use App\Support\AvatarImageProcessor;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * Handles avatar image processing, cloud upload, and replacement logic.
 */
final class AvatarUploadService
{
    public function __construct(
        private readonly AvatarImageProcessor $processor,
    ) {}

    public function upload(User $user, UploadedFile $file): string
    {
        $disk = (string) config('avatars.disk', 'avatars');
        $quality = (int) config('avatars.quality', 85);
        $sizes = config('avatars.sizes', ['standard' => 256, 'high' => 512]);
        $prefix = (string) config('avatars.path_prefix', 'users');

        $this->deleteStoredAvatar($user);

        $standardPath = "{$prefix}/{$user->id}/avatar.webp";
        $highPath = "{$prefix}/{$user->id}/avatar_512.webp";

        $standardBinary = $this->processor->process($file, (int) $sizes['standard'], $quality);
        $highBinary = $this->processor->process($file, (int) $sizes['high'], $quality);

        Storage::disk($disk)->put($standardPath, $standardBinary, [
            'visibility' => 'public',
            'ContentType' => 'image/webp',
            'CacheControl' => 'public, max-age=31536000, immutable',
        ]);

        Storage::disk($disk)->put($highPath, $highBinary, [
            'visibility' => 'public',
            'ContentType' => 'image/webp',
            'CacheControl' => 'public, max-age=31536000, immutable',
        ]);

        return $this->publicUrl($disk, $standardPath);
    }

    public function delete(User $user): void
    {
        $this->deleteStoredAvatar($user);
    }

    private function deleteStoredAvatar(User $user): void
    {
        $disk = (string) config('avatars.disk', 'avatars');
        $prefix = (string) config('avatars.path_prefix', 'users');
        $basePath = "{$prefix}/{$user->id}";

        Storage::disk($disk)->delete([
            "{$basePath}/avatar.webp",
            "{$basePath}/avatar_512.webp",
        ]);

        if ($user->avatar_url === null) {
            return;
        }

        $legacyPath = $this->pathFromUrl($user->avatar_url, $disk);
        if ($legacyPath !== null) {
            Storage::disk($disk)->delete($legacyPath);
        }
    }

    private function publicUrl(string $disk, string $path): string
    {
        $cdnUrl = config('avatars.cdn_url');

        if (is_string($cdnUrl) && $cdnUrl !== '') {
            return rtrim($cdnUrl, '/').'/'.ltrim($path, '/');
        }

        return Storage::disk($disk)->url($path);
    }

    private function pathFromUrl(string $url, string $disk): ?string
    {
        $diskUrl = Storage::disk($disk)->url('');
        $cdnUrl = config('avatars.cdn_url');

        foreach (array_filter([$diskUrl, is_string($cdnUrl) ? $cdnUrl : null]) as $base) {
            if (Str::startsWith($url, $base)) {
                return ltrim(Str::after($url, rtrim($base, '/').'/'), '/');
            }
        }

        return null;
    }
}
