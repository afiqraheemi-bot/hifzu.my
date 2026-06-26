<?php

return [
    'provider' => env('STT_PROVIDER'),

    'deepgram' => [
        'api_key' => env('DEEPGRAM_API_KEY'),
        'endpoint' => env('DEEPGRAM_ENDPOINT', 'https://api.deepgram.com/v1/listen'),
        'model' => env('DEEPGRAM_MODEL', 'nova-3'),
        'language' => env('DEEPGRAM_LANGUAGE', 'ar'),
        'alternatives' => env('DEEPGRAM_ALTERNATIVES', 1),
    ],

    'google' => [
        'credentials' => env('GOOGLE_APPLICATION_CREDENTIALS'),
    ],
];
