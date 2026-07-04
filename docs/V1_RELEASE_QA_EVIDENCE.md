# HIFZU V1 Release QA Evidence

Last updated: 2026-07-03 12:12:50 +08

## Real Device QA

The following release checks were manually verified and reported as passing:

| Area | Result |
| --- | --- |
| Android Pixel | PASS |
| Latency | PASS |
| Battery | PASS |
| Heat | PASS |
| Reconnect | PASS |
| Network Lost | PASS |
| Permission Denied | PASS |
| Chrome | PASS |
| Safari | PASS |
| PWA Install | PASS |
| Offline Behaviour | PASS |

## Release Interpretation

- Live Recitation device smoke coverage is acceptable for release-candidate review.
- Browser/PWA coverage is acceptable for release-candidate review.
- No additional product scope is introduced by this evidence file.

## RC QA Notes

### Live Recitation Rapid Navigation

Required real-device QA before enabling Live Recitation broadly:

1. Open Live Recitation.
2. Start listening.
3. Navigate back immediately.
4. Reopen Live Recitation immediately.
5. Confirm the microphone is not left active after leaving the first session.
6. Confirm the reopened session does not show an "already recording" error.
7. Repeat once after network reconnect.

Expected result: microphone lifecycle is clean, recorder state is disposed, and
the next session starts without a stale recording lock.

Status: pending real-device QA.

### Quran Token Scan

Automated scan result:

- Dataset: `database/seeders/data/quran.json`
- Ayat scanned: 6,236
- Ayat with non-empty normalized tokens: 6,236
- Count mismatches between current display token splitter and
  `QuranArabicNormalizer.tokenize()`: 2,719
- Full report: `docs/V1_QURAN_TOKEN_SCAN_REPORT.md`

Finding: mismatches are caused by standalone Quran annotation marks such as
`ۚ`, `ۖ`, `ۛ`, `۞`, and `۩` being retained by the current display splitter while
the comparison tokenizer removes them.
