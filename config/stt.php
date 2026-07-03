<?php

return [
    'provider' => env('STT_PROVIDER'),

    'deepgram' => [
        'api_key'    => env('DEEPGRAM_API_KEY'),
        'endpoint'   => env('DEEPGRAM_ENDPOINT', 'https://api.deepgram.com/v1/listen'),
        'streaming_endpoint' => env('DEEPGRAM_STREAMING_ENDPOINT', 'wss://api.deepgram.com/v1/listen'),
        'auth_grant_endpoint' => env('DEEPGRAM_AUTH_GRANT_ENDPOINT', 'https://api.deepgram.com/v1/auth/grant'),
        'model'      => env('DEEPGRAM_MODEL', 'nova-3'),
        'language'   => env('DEEPGRAM_LANGUAGE', 'ar'),
        'alternatives' => env('DEEPGRAM_ALTERNATIVES', 1),
        'live_ttl_seconds' => env('DEEPGRAM_LIVE_TTL_SECONDS', 60),
    ],

    'streaming_provider' => env('STT_STREAMING_PROVIDER', 'deepgram'),

    'google' => [
        'credentials' => env('GOOGLE_APPLICATION_CREDENTIALS'),
    ],
];
