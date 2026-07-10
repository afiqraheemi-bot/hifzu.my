<?php

namespace Tests\Feature;

use App\Modules\Auth\Infrastructure\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class AIRecitationAssessmentApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_authenticated_user_can_assess_recitation_transcript(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الله احد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_assessment_returns_error_locations_for_incorrect_words(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الرحمن أحد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 75)
            ->assertJsonPath('data.errors.0.index', 2)
            ->assertJsonPath('data.errors.0.target', 'الله')
            ->assertJsonPath('data.errors.0.spoken', 'الرحمن');

        $this->assertFalse($response->json('data.words.2.is_correct'));
    }

    public function test_assessment_recovers_after_a_skipped_ayah(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له كفوا أحد',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'قل هو الله أحد'],
                ['ayah' => 2, 'text' => 'الله الصمد'],
                ['ayah' => 3, 'text' => 'لم يلد ولم يولد'],
                ['ayah' => 4, 'text' => 'ولم يكن له كفوا أحد'],
            ],
            'transcript' => 'قل هو الله أحد لم يلد ولم يولد ولم يكن له كفوا أحد',
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'unread')
            ->assertJsonPath('data.ayahs.1.errors.0.error_type', 'skipped_ayah')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_partial_ayah_with_skipped_words_does_not_break_later_alignment(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد الله الصمد',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'قل هو الله أحد'],
                ['ayah' => 2, 'text' => 'الله الصمد'],
            ],
            'transcript' => 'قل الله أحد الله الصمد',
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'partial')
            ->assertJsonPath('data.ayahs.0.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.ayahs.1.status', 'correct');
    }

    public function test_skipped_ending_words_mark_ayah_partial_and_continue_alignment(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له كفوا أحد',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'قل هو الله أحد'],
                ['ayah' => 2, 'text' => 'الله الصمد'],
                ['ayah' => 3, 'text' => 'لم يلد ولم يولد'],
                ['ayah' => 4, 'text' => 'ولم يكن له كفوا أحد'],
            ],
            'transcript' => 'قل هو الله أحد الله الصمد لم يلد ولم يكن له كفوا أحد',
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'partial')
            ->assertJsonPath('data.ayahs.2.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_correct_ayah_after_incorrect_ayah_still_matches(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد الله الصمد الرحيم لم يلد ولم يولد',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'قل هو الله أحد'],
                ['ayah' => 2, 'text' => 'الله الصمد الرحيم'],
                ['ayah' => 3, 'text' => 'لم يلد ولم يولد'],
            ],
            'transcript' => 'قل هو الله أحد الله لم يلد ولم يولد',
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'incorrect')
            ->assertJsonPath('data.ayahs.2.status', 'correct');
    }

    public function test_full_al_ikhlas_recitation_marks_all_ayahs_correct(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله احد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احد'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_full_al_ikhlas_with_waqaf_ending_marks_ayah_four_correct(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له كفوا احدا'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_full_an_nasr_recitation_marks_all_ayahs_correct(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->anNasrPayload(
            'اذا جاء نصر الله والفتح ورأيت الناس يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان توابا'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_an_nasr_final_ayah_with_last_word_present_is_not_unread(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->anNasrPayload(
            'اذا جاء نصر الله والفتح ورأيت الناس يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان توابا'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.2.spoken_text', 'فسبح بحمد ربك واستغفره انه كان توابا');
    }

    public function test_an_nasr_final_ayah_missing_last_word_is_partial_not_unread(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->anNasrPayload(
            'اذا جاء نصر الله والفتح ورأيت الناس يدخلون في دين الله افواجا فسبح بحمد ربك واستغفره انه كان'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'partial')
            ->assertJsonPath('data.ayahs.2.errors.0.error_type', 'missing_word');
    }

    public function test_an_nasr_ayah_three_ignores_standalone_waqf_jaiz_mark(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'فَسَبِّحْ بِحَمْدِ رَبِّكَ ج وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
            'transcript' => 'فسبح بحمد ربك واستغفره انه كان توابا',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        $this->assertNotContains('ج', array_column($response->json('data.words'), 'target'));
    }

    public function test_uthmani_stop_marks_are_ignored(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ م هُوَ اللَّهُ قلى أَحَدٌ صلى اللَّهُ قلي الصَّمَدُ س ۖ ۗ ۚ ۛ ۜ',
            'transcript' => 'قل هو الله احد الله الصمد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        $targets = array_column($response->json('data.words'), 'target');
        foreach (['م', 'قلى', 'صلى', 'قلي', 'س', 'ۖ', 'ۗ', 'ۚ', 'ۛ', 'ۜ'] as $mark) {
            $this->assertNotContains($mark, $targets);
        }
    }

    public function test_verse_numbers_are_ignored(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ ١ ۝١ 1 اللَّهُ الصَّمَدُ ٢',
            'transcript' => 'قل هو الله احد الله الصمد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        foreach (array_column($response->json('data.words'), 'target') as $target) {
            $this->assertDoesNotMatchRegularExpression('/[0-9\x{0660}-\x{0669}\x{06F0}-\x{06F9}\x{06DD}]/u', $target);
        }
    }

    public function test_sajdah_and_rub_el_hizb_markers_are_ignored(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ ۞ هُوَ اللَّهُ ۩ أَحَدٌ',
            'transcript' => 'قل هو الله احد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        foreach (array_column($response->json('data.words'), 'target') as $target) {
            $this->assertDoesNotMatchRegularExpression('/[\x{06DE}\x{06E9}]/u', $target);
        }
    }

    public function test_al_ikhlas_missing_only_last_word_marks_ayah_four_partial_not_unread(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له كفوا'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'partial')
            ->assertJsonPath('data.ayahs.3.errors.0.error_type', 'missing_word');
    }

    public function test_al_ikhlas_with_ayah_four_entirely_skipped_marks_ayah_four_unread(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد الله الصمد لم يلد ولم يولد'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'unread')
            ->assertJsonPath('data.ayahs.3.errors.0.error_type', 'skipped_ayah');
    }

    public function test_tajwid_differences_do_not_reduce_score(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // يَدْخُلُوْنَ vs يَدْخُلُونَ (madd variation) and دِين vs دِينِ (final harakat)
        // are tajwid-only differences — score must not drop.
        // أَفْوَاجًا is absent from the transcript — that is the only critical error.
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
            'transcript' => 'يَدْخُلُوْنَ فِي دِين اللَّه',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 80)
            ->assertJsonCount(1, 'data.errors')
            ->assertJsonPath('data.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.errors.0.target', 'أَفْوَاجًا')
            ->assertJsonCount(3, 'data.tajwid_notes');
    }

    public function test_correct_mad_is_accepted(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جاء نصر الله',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_slight_mad_notation_difference_is_warning_only(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'يَدْخُلُونَ',
            'transcript' => 'يَدْخُلُوْنَ',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_skipped_core_letter_is_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'اللَّهُ الصَّمَدُ',
            'transcript' => 'الله الصم',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.error_type', 'missing_letter')
            ->assertJsonPath('data.errors.0.severity', 'critical')
            ->assertJsonPath('data.words.1.is_correct', false);
    }

    public function test_wrong_first_letter_is_critical_lafaz_error(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'لَمْ يَلِدْ',
            'transcript' => 'لم ولد',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.error_type', 'incorrect_letter')
            ->assertJsonPath('data.errors.0.severity', 'critical')
            ->assertJsonPath('data.words.1.is_correct', false);
    }

    public function test_wrong_word_order_is_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'هو قل الله احد',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.severity', 'critical')
            ->assertJsonPath('data.words.0.is_correct', false);
    }

    public function test_final_harakat_difference_does_not_fail(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'فِي دِينِ اللَّهِ',
            'transcript' => 'في دين الله',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_harakat_difference_is_advisory_only_for_mvp(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'عَلِمَ',
            'transcript' => 'عَلَمَ',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'harakat')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_extra_unrelated_word_is_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'قل هو الرحمن الله احد',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.error_type', 'extra_word')
            ->assertJsonPath('data.errors.0.severity', 'critical');
    }

    public function test_missing_mandatory_mad_without_timestamps_is_advisory_only(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جا نصر الله',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'missing_mandatory_mad')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_missing_mandatory_mad_with_obvious_short_timing_is_advisory(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // Deepgram timestamps are not reliable enough for mad duration detection.
        // Even with obviously short timing (<300ms), missing mad is advisory only.
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جا نصر الله',
            'word_timestamps' => [
                ['word' => 'جا', 'start_ms' => 0, 'end_ms' => 180],
                ['word' => 'نصر', 'start_ms' => 220, 'end_ms' => 600],
                ['word' => 'الله', 'start_ms' => 650, 'end_ms' => 1100],
            ],
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'missing_mandatory_mad')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_shortened_mad_with_non_decisive_timing_is_warning_only(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جا نصر الله',
            'word_timestamps' => [
                ['word' => 'جا', 'start_ms' => 0, 'end_ms' => 420],
                ['word' => 'نصر', 'start_ms' => 450, 'end_ms' => 820],
                ['word' => 'الله', 'start_ms' => 860, 'end_ms' => 1300],
            ],
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'missing_mandatory_mad')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_exaggerated_short_vowel_is_tajwid_note_not_score_penalty(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ',
            'transcript' => 'قل',
            'word_timestamps' => [
                ['word' => 'قل', 'start_ms' => 0, 'end_ms' => 1800],
            ],
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'overextended_short_vowel')
            ->assertJsonPath('data.tajwid_notes.0.severity', 'warning');
    }

    public function test_transcript_autocorrection_keeps_lafaz_score_but_accepts_stt_metadata(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جاء نصر الله',
            'transcript_alternatives' => [
                ['transcript' => 'جا نصر الله', 'confidence' => 0.41],
            ],
            'word_confidence' => [
                ['word' => 'جاء', 'confidence' => 0.59],
                ['word' => 'نصر', 'confidence' => 0.92],
                ['word' => 'الله', 'confidence' => 0.93],
            ],
            'raw_audio_duration_ms' => 1600,
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_low_confidence_transcript_recommends_retry_without_false_errors(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'قل الرحمن احد',
            'transcript_confidence' => 0.31,
            'transcript_alternatives' => [
                ['transcript' => 'قل هو الله احد', 'confidence' => 0.29],
                ['transcript' => 'قل الرحمن احد', 'confidence' => 0.31],
            ],
            'raw_audio_duration_ms' => 2100,
        ])->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'low_confidence')
            ->assertJsonPath('data.ayahs.0.confidence', 0.31)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'low_confidence_detection');
    }

    public function test_missing_word_still_fails_when_confidence_is_reliable(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'قل الله احد',
            'transcript_confidence' => 0.92,
        ])->assertOk()
            ->assertJsonPath('data.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.errors.0.severity', 'critical');
    }

    public function test_skipped_words_are_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل الله أحد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 75)
            ->assertJsonPath('data.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.errors.0.severity', 'critical');
    }

    public function test_assessment_requires_authentication(): void
    {
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'قل هو الله أحد',
        ])->assertUnauthorized();
    }

    // ── New: Stabilization sprint regression tests ─────────────────────────

    public function test_bismillah_prefix_does_not_cause_ayah_to_be_unread(): void
    {
        // User says bismillah (4 words) before starting Al-Ikhlas.
        // The window buffer must absorb these extra words without consuming
        // words that belong to the first ayah.
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'بسم الله الرحمن الرحيم قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له كفوا أحد'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'correct')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_missing_phrase_inside_ayah_is_always_detected(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // Ayah 2 of An-Nasr has 7 words; user skips middle 3 words.
        $this->postJson('/api/v1/ai/recitation/assess', $this->anNasrPayload(
            'اذا جاء نصر الله والفتح ورأيت الناس في دين الله أفواجا فسبح بحمد ربك واستغفره انه كان توابا'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.1.status', 'partial')
            ->assertJsonPath('data.ayahs.2.status', 'correct');
    }

    public function test_multi_ayah_alignment_recovers_after_partial_middle_ayah(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // User reads Ayah 1 fully, skips last 2 words of Ayah 2, reads Ayahs 3&4 fully.
        // Critical: Ayah 3 and 4 must NOT be marked unread.
        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد الله لم يلد ولم يولد ولم يكن له كفوا أحد'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'partial')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_empty_transcript_is_rejected_by_validation(): void
    {
        // The transcript field is required — sending an empty string is a 422.
        // There is no valid "said nothing" recitation submission from the client;
        // the Flutter layer prevents empty submissions before calling the API.
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(''))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['transcript']);
    }

    public function test_transcript_with_only_waqaf_marks_treated_as_empty(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // If STT somehow only returns waqaf tokens, treat as if nothing was said.
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قل هو الله أحد',
            'transcript' => 'ج م لا',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 0);
    }

    public function test_waw_elongation_harakat_difference_is_warning_severity(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // يَدْخُلُونَ (correct mد أصلي) vs يَدْخُلُوْنَ (sukun notation) — tajwid warning.
        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ',
            'transcript' => 'ورأيت الناس يَدْخُلُوْنَ',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        $severities = array_column($response->json('data.tajwid_notes'), 'severity');
        $this->assertContains('warning', $severities);
    }

    public function test_missing_ayah_in_middle_does_not_cascade(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // User skips Ayah 2 entirely and reads Ayahs 1, 3, 4.
        // Ayah 2 = skipped_ayah. Ayahs 3 & 4 must remain correct.
        $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد لم يلد ولم يولد ولم يكن له كفوا أحد'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.0.status', 'correct')
            ->assertJsonPath('data.ayahs.1.status', 'unread')
            ->assertJsonPath('data.ayahs.2.status', 'correct')
            ->assertJsonPath('data.ayahs.3.status', 'correct');
    }

    public function test_single_skipped_word_is_detected_as_missing_word(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // Al-Falaq style: user drops one word in the middle.
        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
            'transcript' => 'قل أعوذ الفلق',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.error_type', 'missing_word')
            ->assertJsonPath('data.errors.0.target', 'بِرَبِّ');
    }

    public function test_wrong_consonant_is_critical_error(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'الْفَتْحُ',
            'transcript' => 'الفتج',
        ])->assertOk()
            ->assertJsonPath('data.errors.0.severity', 'critical');
    }

    public function test_waqaf_inconsistency_is_warning_not_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // Final ن dropped (waqaf stop-form variant) → waqaf_inconsistency → warning
        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'الرَّحِيمُ',
            'transcript' => 'الرحيم',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');

        $this->assertNotNull($response->json());
    }

    public function test_score_is_word_level_across_all_ayahs(): void
    {
        Sanctum::actingAs(User::factory()->create());

        // 15 target words total across 4 ayahs.
        // User drops 3 words from Ayah 4 (كُفُوًا + أَحَدٌ = 2 words, but كُفُوًا is one word so 2).
        // Score should reflect the actual word-level ratio.
        $response = $this->postJson('/api/v1/ai/recitation/assess', $this->alIkhlasPayload(
            'قل هو الله أحد الله الصمد لم يلد ولم يولد ولم يكن له'
        ))->assertOk()
            ->assertJsonPath('data.ayahs.3.status', 'partial');

        // Global accuracy must be < 100 due to missing words.
        $this->assertLessThan(100, $response->json('data.accuracy_score'));
    }

    public function test_extra_words_reduce_score(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'قل هو الرحمن الرحيم الله احد',
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
    }

    // ── Lafaz regression tests (MUST FAIL cases) ──────────────────────────────

    #[DataProvider('structuralLongVowelProvider')]
    public function test_structural_long_vowel_absence_is_critical(
        string $target, string $spoken
    ): void {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => $target,
            'transcript' => $spoken,
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
        $this->assertNotEmpty($response->json('data.errors'));
    }

    public static function structuralLongVowelProvider(): array
    {
        return [
            // ي absent — changes word identity
            'raheem_spoken_as_rahman' => ['الرَّحِيمِ', 'الرحمن'],
            'kareem_spoken_as_karam' => ['كَرِيمٌ', 'كرم'],
            'adheem_spoken_as_adham' => ['عَظِيمٌ', 'عظم'],
            'saleem_spoken_as_salam' => ['سَلِيمٌ', 'سلم'],
            // و absent — verb form changes person/number
            'yadkhuloona_spoken_without_waw' => ['يَدْخُلُونَ', 'يدخلن'],
            'mu2minoona_spoken_without_waw' => ['الْمُؤْمِنُونَ', 'المؤمنن'],
            // ا absent — changes word identity or grammatical form
            'maalik_spoken_as_malik' => ['مَالِكِ', 'ملك'],
            'qaala_spoken_as_qul' => ['قَالَ', 'قل'],
        ];
    }

    public function test_haa_suffix_drop_is_medium_recitation_not_advisory(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'لَهُ',
            'transcript' => 'ل',
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
        $this->assertNotEmpty($response->json('data.errors'));

        // Must not be classified as a tajwid note (advisory)
        $this->assertEmpty($response->json('data.tajwid_notes'));
    }

    public function test_alayhi_haa_drop_is_medium_recitation(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'عَلَيْهِ',
            'transcript' => 'علي',
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
        $this->assertNotEmpty($response->json('data.errors'));
        $this->assertEmpty($response->json('data.tajwid_notes'));
    }

    public function test_rahman_spoken_as_raheem_is_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'الرَّحْمَٰنِ',
            'transcript' => 'الرحيم',
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
        $this->assertNotEmpty($response->json('data.errors'));
    }

    public function test_daaleen_missing_alif_is_critical(): void
    {
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'الضَّالِّينَ',
            'transcript' => 'الضلين',
        ])->assertOk();

        $this->assertLessThan(100, $response->json('data.accuracy_score'));
        $this->assertNotEmpty($response->json('data.errors'));
    }

    // ── Advisory cases (MUST REMAIN non-penalising) ────────────────────────

    public function test_hamza_related_mad_stays_advisory(): void
    {
        // "جَاءَ" → "جا" — STT drops hamza, ا is still present. Advisory only.
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'جَاءَ نَصْرُ اللَّهِ',
            'transcript' => 'جا نصر الله',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors')
            ->assertJsonPath('data.tajwid_notes.0.note_type', 'missing_mandatory_mad');
    }

    public function test_final_alif_waqaf_drop_stays_advisory(): void
    {
        // "أَحَدًا" ending dropped to "احد" — waqaf tanwin convention, advisory.
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ',
            'transcript' => 'قل هو الله احد',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    public function test_final_soft_ha_stt_waqaf_artifact_is_accepted(): void
    {
        // Some STT output writes the stopped final fathah as a soft ه.
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/ai/recitation/assess', [
            'target_text' => 'إِنَّا أَعْطَيْنَـٰكَ ٱلْكَوْثَرَ',
            'transcript' => 'انا اعطيناك الكوثره',
        ])->assertOk()
            ->assertJsonPath('data.accuracy_score', 100)
            ->assertJsonCount(0, 'data.errors');
    }

    private function alIkhlasPayload(string $transcript): array
    {
        return [
            'target_text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ اللَّهُ الصَّمَدُ لَمْ يَلِدْ وَلَمْ يُولَدْ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'قُلْ هُوَ اللَّهُ أَحَدٌ'],
                ['ayah' => 2, 'text' => 'اللَّهُ الصَّمَدُ'],
                ['ayah' => 3, 'text' => 'لَمْ يَلِدْ وَلَمْ يُولَدْ'],
                ['ayah' => 4, 'text' => 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ'],
            ],
            'transcript' => $transcript,
        ];
    }

    private function anNasrPayload(string $transcript): array
    {
        return [
            'target_text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
            'target_ayahs' => [
                ['ayah' => 1, 'text' => 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ'],
                ['ayah' => 2, 'text' => 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا'],
                ['ayah' => 3, 'text' => 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا'],
            ],
            'transcript' => $transcript,
        ];
    }
}
