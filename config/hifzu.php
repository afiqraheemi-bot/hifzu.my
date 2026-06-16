<?php

return [
    'quran_audio' => [
        'base_url' => env('QURAN_AUDIO_BASE_URL', 'https://cdn.islamic.network/quran/audio'),
        'bitrate' => env('QURAN_AUDIO_BITRATE', '128'),
        'edition' => env('QURAN_AUDIO_EDITION', 'ar.alafasy'),
    ],
];
