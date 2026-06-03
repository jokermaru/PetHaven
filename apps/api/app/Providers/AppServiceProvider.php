<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Broadcast;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        $this->configureRateLimiters();
        $this->configureBroadcasting();
    }

    private function configureBroadcasting(): void
    {
        Broadcast::routes(['middleware' => ['api', 'auth:sanctum']]);

        require base_path('routes/channels.php');
    }

    /**
     * Per CLAUDE.md security rules, public auth endpoints must be
     * rate-limited to deter credential-stuffing and spam registration.
     *
     * Limits are intentionally tight: 6 attempts per minute, keyed by
     * email + IP so legitimate users on a shared NAT aren't penalised
     * by other users on the same network.
     */
    private function configureRateLimiters(): void
    {
        RateLimiter::for('auth', function (Request $request): Limit {
            $email = (string) $request->input('email', '');
            $key = mb_strtolower($email).'|'.$request->ip();

            return Limit::perMinute(6)->by($key);
        });
    }
}
