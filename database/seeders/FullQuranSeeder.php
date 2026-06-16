<?php

namespace Database\Seeders;

use App\Modules\Hafazan\Infrastructure\Models\Ayah;
use App\Modules\Hafazan\Infrastructure\Models\Surah;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class FullQuranSeeder extends Seeder
{
    public function run(): void
    {
        $surahs = json_decode(
            file_get_contents(__DIR__.'/data/quran.json'),
            associative: true,
            flags: JSON_THROW_ON_ERROR,
        );

        DB::transaction(function () use ($surahs): void {
            foreach ($surahs as $surahData) {
                $ayahs = $surahData['ayahs'];
                unset($surahData['ayahs']);

                $surah = Surah::query()->updateOrCreate(
                    ['surah_number' => $surahData['surah_number']],
                    $surahData,
                );

                foreach ($ayahs as $ayahData) {
                    $globalNumber = $ayahData['global_number'];
                    unset($ayahData['global_number']);

                    Ayah::query()->updateOrCreate(
                        ['surah_id' => $surah->id, 'ayah_number' => $ayahData['ayah_number']],
                        [
                            ...$ayahData,
                            'text_translation' => null,
                            'audio_url' => $this->audioUrl($globalNumber),
                        ],
                    );
                }
            }
        });
    }

    private function audioUrl(int $globalAyahNumber): string
    {
        $audio = config('hifzu.quran_audio');

        return sprintf(
            '%s/%s/%s/%d.mp3',
            rtrim($audio['base_url'], '/'),
            $audio['bitrate'],
            $audio['edition'],
            $globalAyahNumber,
        );
    }
}
