import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hifzu_mobile/features/ai_recitation/application/recitation_audio_recorder.dart';
import 'package:hifzu_mobile/features/ai_recitation/data/datasources/recitation_assessment_remote_data_source.dart';
import 'package:hifzu_mobile/features/ai_recitation/domain/entities/recitation_assessment.dart';

void main() {
  test('assessAudio posts multipart audio to backend STT endpoint', () async {
    RequestOptions? captured;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          captured = options;
          handler.resolve(
            Response<Map<String, dynamic>>(
              requestOptions: options,
              data: {
                'data': {
                  'target_text': 'قل هو الله أحد',
                  'transcript': 'قل هو الله احد',
                  'accuracy_score': 100,
                  'words': [
                    {
                      'index': 0,
                      'target': 'قل',
                      'spoken': 'قل',
                      'is_correct': true,
                    },
                  ],
                  'errors': [],
                  'ayahs': [
                    {
                      'ayah': 1,
                      'target_text': 'قل هو الله أحد',
                      'spoken_text': 'قل هو الله احد',
                      'status': 'correct',
                      'confidence': 1,
                      'words': [],
                      'errors': [],
                    },
                  ],
                  'tajwid_notes': [],
                },
              },
            ),
          );
        },
      ),
    );

    final result = await RecitationAssessmentRemoteDataSource(dio).assessAudio(
      targetText: 'قل هو الله أحد',
      targetAyahs: const [
        RecitationTargetAyah(ayah: 1, text: 'قل هو الله أحد'),
      ],
      audio: RecordedRecitationAudio(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        filename: 'recitation.wav',
        contentType: 'audio/wav',
        sampleRate: 16000,
        channels: 1,
        encoding: 'linear16',
      ),
    );

    expect(result.accuracyScore, 100);
    expect(captured?.path, '/ai/recitation/assess-audio');
    expect(captured?.data, isA<FormData>());
    final formData = captured!.data as FormData;
    expect(
      formData.fields.any(
        (field) =>
            field.key == 'target_text' && field.value == 'قل هو الله أحد',
      ),
      isTrue,
    );
    expect(formData.files.single.key, 'audio');
    expect(formData.files.single.value.filename, 'recitation.wav');
    expect(formData.files.single.value.contentType.toString(), 'audio/wav');
  });
}
