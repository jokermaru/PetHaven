<?php

declare(strict_types=1);

namespace App\Support;

use Illuminate\Http\UploadedFile;
use RuntimeException;

/**
 * Server-side avatar processing: square crop, resize, WebP encode, EXIF strip.
 */
final class AvatarImageProcessor
{
    public function process(UploadedFile $file, int $size, int $quality = 85): string
    {
        $image = $this->loadImage($file);
        $image = $this->autoOrient($image, $file);
        $image = $this->centerSquareCrop($image);
        $image = $this->resize($image, $size, $size);

        return $this->encodeWebp($image, $quality);
    }

    /**
     * @return \GdImage
     */
    private function loadImage(UploadedFile $file): \GdImage
    {
        $path = $file->getRealPath();

        if ($path === false) {
            throw new RuntimeException('Unable to read uploaded avatar.');
        }

        $image = match ($file->getMimeType()) {
            'image/jpeg', 'image/jpg' => imagecreatefromjpeg($path),
            'image/png' => imagecreatefrompng($path),
            'image/webp' => imagecreatefromwebp($path),
            default => throw new RuntimeException('Unsupported avatar image type.'),
        };

        if ($image === false) {
            throw new RuntimeException('Unable to decode avatar image.');
        }

        return $image;
    }

    /**
     * @param  \GdImage  $image
     * @return \GdImage
     */
    private function autoOrient(\GdImage $image, UploadedFile $file): \GdImage
    {
        if (! function_exists('exif_read_data')) {
            return $image;
        }

        $mime = $file->getMimeType();
        if (! in_array($mime, ['image/jpeg', 'image/jpg'], true)) {
            return $image;
        }

        $path = $file->getRealPath();
        if ($path === false) {
            return $image;
        }

        $exif = @exif_read_data($path);
        if (! is_array($exif) || ! isset($exif['Orientation'])) {
            return $image;
        }

        return match ((int) $exif['Orientation']) {
            3 => imagerotate($image, 180, 0) ?: $image,
            6 => imagerotate($image, -90, 0) ?: $image,
            8 => imagerotate($image, 90, 0) ?: $image,
            default => $image,
        };
    }

    /**
     * @param  \GdImage  $image
     * @return \GdImage
     */
    private function centerSquareCrop(\GdImage $image): \GdImage
    {
        $width = imagesx($image);
        $height = imagesy($image);
        $side = min($width, $height);
        $x = (int) floor(($width - $side) / 2);
        $y = (int) floor(($height - $side) / 2);

        $cropped = imagecrop($image, [
            'x' => $x,
            'y' => $y,
            'width' => $side,
            'height' => $side,
        ]);

        if ($cropped === false) {
            throw new RuntimeException('Unable to crop avatar image.');
        }

        return $cropped;
    }

    /**
     * @param  \GdImage  $image
     * @return \GdImage
     */
    private function resize(\GdImage $image, int $width, int $height): \GdImage
    {
        $resized = imagecreatetruecolor($width, $height);

        if ($resized === false) {
            throw new RuntimeException('Unable to allocate resized avatar image.');
        }

        imagealphablending($resized, false);
        imagesavealpha($resized, true);

        $success = imagecopyresampled(
            $resized,
            $image,
            0,
            0,
            0,
            0,
            $width,
            $height,
            imagesx($image),
            imagesy($image),
        );

        if (! $success) {
            throw new RuntimeException('Unable to resize avatar image.');
        }

        return $resized;
    }

    /**
     * @param  \GdImage  $image
     */
    private function encodeWebp(\GdImage $image, int $quality): string
    {
        if (! function_exists('imagewebp')) {
            throw new RuntimeException('WebP encoding is not available on this server.');
        }

        ob_start();
        $success = imagewebp($image, null, $quality);
        $binary = ob_get_clean();

        if (! $success || $binary === false) {
            throw new RuntimeException('Unable to encode avatar as WebP.');
        }

        return $binary;
    }
}
