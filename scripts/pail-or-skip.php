<?php

// Laravel Pail requires `pcntl` (and `pcntl_fork`) which isn't available on Windows.
// Make `composer run dev` work cross-platform by skipping Pail when `pcntl` is missing.

if (! function_exists('pcntl_fork')) {
    fwrite(STDERR, "Pail skipped (pcntl not available on this platform).\n");
    exit(0);
}

passthru('php artisan pail --timeout=0', $exitCode);
exit($exitCode);
