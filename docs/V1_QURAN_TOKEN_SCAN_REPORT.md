# HIFZU V1 Quran Token Scan Report

Generated: 2026-07-03

Scope: `database/seeders/data/quran.json` (`text_uthmani`) used by Mutalaah, Hafazan, and Murajaah.

Rule: current Live Recitation display-token splitter count must equal `QuranArabicNormalizer.tokenize()` count.

## Summary

| Metric | Result |
| --- | ---: |
| Total ayat scanned | 6236 |
| Ayat with non-empty normalized tokens | 6236 |
| Ayat with zero normalized tokens | 0 |
| Count mismatches | 2719 |

## Annotation Tokens Causing Mismatch

| Token | Count |
| --- | ---: |
| `ۚ` | 1972 |
| `ۖ` | 1682 |
| `ۗ` | 603 |
| `۞` | 199 |
| `ۙ` | 68 |
| `ۘ` | 22 |
| `۩` | 15 |
| `ۛ` | 12 |
| `ۜ` | 5 |

## Failing Ayat

| Ayah | Surah | Display tokens | Normalized tokens | Extra display-only token(s) |
| --- | --- | ---: | ---: | --- |
| 2:2 | Al-Baqara | 9 | 7 | ۛ ۛ |
| 2:5 | Al-Baqara | 9 | 8 | ۖ |
| 2:7 | Al-Baqara | 14 | 12 | ۖ ۖ |
| 2:10 | Al-Baqara | 13 | 12 | ۖ |
| 2:13 | Al-Baqara | 20 | 19 | ۗ |
| 2:19 | Al-Baqara | 20 | 19 | ۚ |
| 2:20 | Al-Baqara | 28 | 25 | ۖ ۚ ۚ |
| 2:22 | Al-Baqara | 24 | 23 | ۖ |
| 2:24 | Al-Baqara | 14 | 13 | ۖ |
| 2:25 | Al-Baqara | 39 | 34 | ۖ ۙ ۖ ۖ ۖ |
| 2:26 | Al-Baqara | 44 | 39 | ۞ ۚ ۖ ۘ ۚ |
| 2:27 | Al-Baqara | 21 | 20 | ۚ |
| 2:28 | Al-Baqara | 14 | 13 | ۖ |
| 2:29 | Al-Baqara | 20 | 19 | ۚ |
| 2:30 | Al-Baqara | 30 | 28 | ۖ ۖ |
| 2:32 | Al-Baqara | 13 | 12 | ۖ |
| 2:33 | Al-Baqara | 23 | 22 | ۖ |
| 2:36 | Al-Baqara | 21 | 19 | ۖ ۖ |
| 2:37 | Al-Baqara | 12 | 11 | ۚ |
| 2:38 | Al-Baqara | 18 | 17 | ۖ |
| 2:39 | Al-Baqara | 11 | 10 | ۖ |
| 2:41 | Al-Baqara | 19 | 18 | ۖ |
| 2:44 | Al-Baqara | 12 | 10 | ۞ ۚ |
| 2:45 | Al-Baqara | 9 | 8 | ۚ |
| 2:49 | Al-Baqara | 19 | 18 | ۚ |
| 2:54 | Al-Baqara | 27 | 26 | ۚ |
| 2:57 | Al-Baqara | 20 | 18 | ۖ ۖ |
| 2:58 | Al-Baqara | 21 | 20 | ۚ |
| 2:60 | Al-Baqara | 32 | 28 | ۞ ۖ ۖ ۖ |
| 2:61 | Al-Baqara | 64 | 59 | ۖ ۚ ۗ ۗ ۗ |
| 2:64 | Al-Baqara | 14 | 13 | ۖ |
| 2:67 | Al-Baqara | 22 | 20 | ۖ ۖ |
| 2:68 | Al-Baqara | 25 | 23 | ۚ ۖ |
| 2:69 | Al-Baqara | 19 | 18 | ۚ |
| 2:71 | Al-Baqara | 26 | 24 | ۚ ۚ |
| 2:72 | Al-Baqara | 11 | 10 | ۖ |
| 2:73 | Al-Baqara | 12 | 11 | ۚ |
| 2:74 | Al-Baqara | 41 | 37 | ۚ ۚ ۚ ۗ |
| 2:75 | Al-Baqara | 20 | 19 | ۞ |
| 2:76 | Al-Baqara | 24 | 23 | ۚ |
| 2:79 | Al-Baqara | 25 | 24 | ۖ |
| 2:80 | Al-Baqara | 25 | 23 | ۚ ۖ |
| 2:81 | Al-Baqara | 14 | 13 | ۖ |
| 2:82 | Al-Baqara | 11 | 10 | ۖ |
| 2:85 | Al-Baqara | 53 | 49 | ۚ ۚ ۖ ۗ |
| 2:86 | Al-Baqara | 14 | 13 | ۖ |
| 2:87 | Al-Baqara | 30 | 28 | ۖ ۗ |
| 2:88 | Al-Baqara | 11 | 10 | ۚ |
| 2:89 | Al-Baqara | 27 | 26 | ۚ |
| 2:90 | Al-Baqara | 29 | 27 | ۖ ۚ |
| 2:91 | Al-Baqara | 31 | 30 | ۗ |
| 2:92 | Al-Baqara | 12 | 11 | ۞ |
| 2:93 | Al-Baqara | 29 | 27 | ۖ ۚ |
| 2:95 | Al-Baqara | 10 | 9 | ۗ |
| 2:96 | Al-Baqara | 27 | 25 | ۚ ۗ |
| 2:99 | Al-Baqara | 11 | 10 | ۖ |
| 2:100 | Al-Baqara | 11 | 10 | ۚ |
| 2:102 | Al-Baqara | 82 | 74 | ۖ ۚ ۖ ۚ ۚ ۚ ۚ ۚ |
| 2:103 | Al-Baqara | 13 | 12 | ۖ |
| 2:104 | Al-Baqara | 13 | 12 | ۗ |
| 2:105 | Al-Baqara | 27 | 25 | ۗ ۚ |
| 2:106 | Al-Baqara | 21 | 19 | ۞ ۗ |
| 2:107 | Al-Baqara | 18 | 17 | ۗ |
| 2:108 | Al-Baqara | 19 | 18 | ۗ |
| 2:109 | Al-Baqara | 35 | 33 | ۖ ۗ |
| 2:110 | Al-Baqara | 19 | 17 | ۚ ۗ |
| 2:111 | Al-Baqara | 20 | 18 | ۗ ۗ |
| 2:113 | Al-Baqara | 33 | 31 | ۗ ۚ |
| 2:114 | Al-Baqara | 32 | 30 | ۚ ۚ |
| 2:115 | Al-Baqara | 14 | 12 | ۚ ۚ |
| 2:116 | Al-Baqara | 17 | 14 | ۗ ۖ ۖ |
| 2:117 | Al-Baqara | 12 | 11 | ۖ |
| 2:118 | Al-Baqara | 27 | 24 | ۗ ۘ ۗ |
| 2:119 | Al-Baqara | 11 | 10 | ۖ |
| 2:120 | Al-Baqara | 34 | 31 | ۗ ۗ ۙ |
| 2:121 | Al-Baqara | 16 | 15 | ۗ |
| 2:124 | Al-Baqara | 23 | 19 | ۞ ۖ ۖ ۖ |
| 2:125 | Al-Baqara | 23 | 22 | ۖ |
| 2:126 | Al-Baqara | 32 | 30 | ۖ ۖ |
| 2:127 | Al-Baqara | 15 | 14 | ۖ |
| 2:128 | Al-Baqara | 18 | 17 | ۖ |
| 2:129 | Al-Baqara | 17 | 16 | ۚ |
| 2:130 | Al-Baqara | 20 | 18 | ۚ ۖ |
| 2:131 | Al-Baqara | 10 | 9 | ۖ |
| 2:134 | Al-Baqara | 17 | 15 | ۖ ۖ |
| 2:135 | Al-Baqara | 17 | 15 | ۗ ۖ |
| 2:137 | Al-Baqara | 22 | 19 | ۖ ۖ ۚ |
| 2:138 | Al-Baqara | 12 | 10 | ۖ ۖ |
| 2:140 | Al-Baqara | 33 | 30 | ۗ ۗ ۗ |
| 2:141 | Al-Baqara | 17 | 15 | ۖ ۖ |
| 2:142 | Al-Baqara | 24 | 21 | ۞ ۚ ۚ |
| 2:143 | Al-Baqara | 49 | 45 | ۗ ۚ ۗ ۚ |
| 2:144 | Al-Baqara | 39 | 34 | ۖ ۚ ۚ ۗ ۗ |
| 2:145 | Al-Baqara | 36 | 32 | ۚ ۚ ۚ ۙ |
| 2:146 | Al-Baqara | 15 | 14 | ۖ |
| 2:147 | Al-Baqara | 8 | 7 | ۖ |
| 2:148 | Al-Baqara | 22 | 19 | ۖ ۚ ۚ |
| 2:149 | Al-Baqara | 19 | 17 | ۖ ۗ |
| 2:150 | Al-Baqara | 32 | 31 | ۚ |
| 2:153 | Al-Baqara | 11 | 10 | ۚ |
| 2:154 | Al-Baqara | 14 | 13 | ۚ |
| 2:155 | Al-Baqara | 13 | 12 | ۗ |
| 2:157 | Al-Baqara | 10 | 9 | ۖ |
| 2:158 | Al-Baqara | 27 | 24 | ۞ ۖ ۚ |
| 2:159 | Al-Baqara | 21 | 20 | ۙ |
| 2:160 | Al-Baqara | 12 | 11 | ۚ |
| 2:162 | Al-Baqara | 10 | 9 | ۖ |
| 2:163 | Al-Baqara | 10 | 9 | ۖ |
| 2:165 | Al-Baqara | 33 | 31 | ۖ ۗ |
| 2:167 | Al-Baqara | 25 | 23 | ۗ ۖ |
| 2:168 | Al-Baqara | 17 | 16 | ۚ |
| 2:170 | Al-Baqara | 23 | 22 | ۗ |
| 2:171 | Al-Baqara | 19 | 18 | ۚ |
| 2:173 | Al-Baqara | 27 | 25 | ۖ ۚ |
| 2:174 | Al-Baqara | 30 | 29 | ۙ |
| 2:175 | Al-Baqara | 12 | 11 | ۚ |
| 2:176 | Al-Baqara | 15 | 14 | ۗ |
| 2:177 | Al-Baqara | 55 | 51 | ۞ ۖ ۗ ۖ |
| 2:178 | Al-Baqara | 41 | 37 | ۖ ۚ ۗ ۗ |
| 2:180 | Al-Baqara | 17 | 16 | ۖ |
| 2:181 | Al-Baqara | 14 | 13 | ۚ |
| 2:182 | Al-Baqara | 17 | 16 | ۚ |
| 2:184 | Al-Baqara | 37 | 32 | ۚ ۚ ۖ ۚ ۖ |
| 2:185 | Al-Baqara | 47 | 44 | ۚ ۖ ۗ |
| 2:186 | Al-Baqara | 19 | 17 | ۖ ۖ |
| 2:187 | Al-Baqara | 73 | 65 | ۚ ۗ ۖ ۚ ۖ ۚ ۗ ۗ |
| 2:189 | Al-Baqara | 32 | 27 | ۞ ۖ ۗ ۗ ۚ |
| 2:190 | Al-Baqara | 14 | 13 | ۚ |
| 2:191 | Al-Baqara | 29 | 25 | ۚ ۚ ۖ ۗ |
| 2:193 | Al-Baqara | 16 | 15 | ۖ |
| 2:194 | Al-Baqara | 24 | 22 | ۚ ۚ |
| 2:195 | Al-Baqara | 16 | 14 | ۛ ۛ |
| 2:196 | Al-Baqara | 81 | 73 | ۚ ۖ ۚ ۚ ۚ ۗ ۗ ۚ |
| 2:197 | Al-Baqara | 33 | 29 | ۚ ۗ ۗ ۚ |
| 2:198 | Al-Baqara | 28 | 26 | ۚ ۖ |
| 2:199 | Al-Baqara | 13 | 12 | ۚ |
| 2:200 | Al-Baqara | 25 | 24 | ۗ |
| 2:202 | Al-Baqara | 9 | 8 | ۚ |
| 2:203 | Al-Baqara | 29 | 25 | ۞ ۚ ۚ ۗ |
| 2:205 | Al-Baqara | 15 | 14 | ۗ |
| 2:206 | Al-Baqara | 14 | 12 | ۚ ۚ |
| 2:207 | Al-Baqara | 12 | 11 | ۗ |
| 2:208 | Al-Baqara | 16 | 15 | ۚ |
| 2:210 | Al-Baqara | 18 | 17 | ۚ |
| 2:211 | Al-Baqara | 21 | 20 | ۗ |
| 2:212 | Al-Baqara | 22 | 20 | ۘ ۗ |
| 2:213 | Al-Baqara | 52 | 49 | ۚ ۖ ۗ |
| 2:214 | Al-Baqara | 32 | 30 | ۖ ۗ |
| 2:215 | Al-Baqara | 24 | 22 | ۖ ۗ |
| 2:216 | Al-Baqara | 28 | 25 | ۖ ۖ ۗ |
| 2:217 | Al-Baqara | 64 | 57 | ۖ ۖ ۚ ۗ ۚ ۖ ۖ |
| 2:218 | Al-Baqara | 17 | 16 | ۚ |
| 2:219 | Al-Baqara | 30 | 26 | ۞ ۖ ۗ ۗ |
| 2:220 | Al-Baqara | 32 | 26 | ۗ ۖ ۖ ۚ ۚ ۚ |
| 2:221 | Al-Baqara | 45 | 39 | ۚ ۗ ۚ ۗ ۖ ۖ |
| 2:222 | Al-Baqara | 31 | 27 | ۖ ۖ ۖ ۚ |
| 2:223 | Al-Baqara | 19 | 16 | ۖ ۚ ۗ |
| 2:224 | Al-Baqara | 15 | 14 | ۗ |
| 2:225 | Al-Baqara | 15 | 14 | ۗ |
| 2:226 | Al-Baqara | 14 | 13 | ۖ |
| 2:228 | Al-Baqara | 45 | 40 | ۚ ۚ ۚ ۚ ۗ |
| 2:229 | Al-Baqara | 51 | 46 | ۖ ۗ ۖ ۗ ۚ |
| 2:230 | Al-Baqara | 32 | 30 | ۗ ۗ |
| 2:231 | Al-Baqara | 50 | 45 | ۚ ۚ ۚ ۚ ۚ |
| 2:232 | Al-Baqara | 36 | 33 | ۗ ۗ ۗ |
| 2:233 | Al-Baqara | 73 | 64 | ۞ ۖ ۚ ۚ ۚ ۚ ۗ ۗ ۗ |
| 2:234 | Al-Baqara | 27 | 25 | ۖ ۗ |
| 2:235 | Al-Baqara | 51 | 47 | ۚ ۚ ۚ ۚ |
| 2:236 | Al-Baqara | 27 | 25 | ۚ ۖ |
| 2:237 | Al-Baqara | 38 | 35 | ۚ ۚ ۚ |
| 2:239 | Al-Baqara | 16 | 15 | ۖ |
| 2:240 | Al-Baqara | 29 | 27 | ۚ ۗ |
| 2:241 | Al-Baqara | 7 | 6 | ۖ |
| 2:243 | Al-Baqara | 30 | 28 | ۞ ۚ |
| 2:245 | Al-Baqara | 17 | 16 | ۚ |
| 2:246 | Al-Baqara | 58 | 54 | ۖ ۖ ۖ ۗ |
| 2:247 | Al-Baqara | 47 | 43 | ۚ ۚ ۖ ۚ |
| 2:248 | Al-Baqara | 31 | 30 | ۚ |
| 2:249 | Al-Baqara | 64 | 60 | ۚ ۚ ۚ ۗ |
| 2:251 | Al-Baqara | 28 | 27 | ۗ |
| 2:252 | Al-Baqara | 10 | 9 | ۚ |
| 2:253 | Al-Baqara | 58 | 52 | ۞ ۘ ۖ ۚ ۗ ۚ |
| 2:254 | Al-Baqara | 22 | 21 | ۗ |
| 2:255 | Al-Baqara | 58 | 50 | ۚ ۚ ۗ ۚ ۖ ۚ ۖ ۚ |
| 2:256 | Al-Baqara | 27 | 24 | ۖ ۚ ۗ |
| 2:257 | Al-Baqara | 27 | 24 | ۖ ۗ ۖ |
| 2:258 | Al-Baqara | 45 | 43 | ۖ ۗ |
| 2:259 | Al-Baqara | 74 | 67 | ۖ ۖ ۖ ۖ ۖ ۖ ۚ |
| 2:260 | Al-Baqara | 43 | 39 | ۖ ۖ ۖ ۚ |
| 2:261 | Al-Baqara | 26 | 24 | ۗ ۗ |
| 2:262 | Al-Baqara | 25 | 24 | ۙ |
| 2:263 | Al-Baqara | 13 | 11 | ۞ ۗ |
| 2:264 | Al-Baqara | 41 | 38 | ۖ ۖ ۗ |
| 2:265 | Al-Baqara | 28 | 27 | ۗ |
| 2:266 | Al-Baqara | 36 | 35 | ۗ |
| 2:267 | Al-Baqara | 31 | 29 | ۖ ۚ |
| 2:268 | Al-Baqara | 15 | 13 | ۖ ۗ |
| 2:269 | Al-Baqara | 18 | 16 | ۚ ۗ |
| 2:270 | Al-Baqara | 16 | 15 | ۗ |
| 2:271 | Al-Baqara | 23 | 20 | ۖ ۚ ۗ |
| 2:272 | Al-Baqara | 32 | 28 | ۞ ۗ ۚ ۚ |
| 2:273 | Al-Baqara | 31 | 30 | ۗ |
| 2:275 | Al-Baqara | 50 | 45 | ۚ ۗ ۚ ۖ ۖ |
| 2:276 | Al-Baqara | 12 | 11 | ۗ |
| 2:279 | Al-Baqara | 18 | 17 | ۖ |
| 2:280 | Al-Baqara | 16 | 14 | ۚ ۖ |
| 2:281 | Al-Baqara | 16 | 15 | ۖ |
| 2:282 | Al-Baqara | 144 | 128 | ۚ ۚ ۚ ۚ ۚ ۖ ۚ ۚ ۚ ۖ ۗ ۚ ۚ ۗ ۖ ۗ |
| 2:283 | Al-Baqara | 37 | 32 | ۞ ۖ ۗ ۚ ۗ |
| 2:284 | Al-Baqara | 31 | 28 | ۗ ۖ ۗ |
| 2:285 | Al-Baqara | 30 | 27 | ۚ ۚ ۖ |
| 2:286 | Al-Baqara | 55 | 49 | ۚ ۗ ۚ ۚ ۖ ۚ |
| 3:4 | Aal-i-Imraan | 20 | 18 | ۗ ۗ |
| 3:6 | Aal-i-Imraan | 14 | 13 | ۚ |
| 3:7 | Aal-i-Imraan | 50 | 46 | ۖ ۗ ۗ ۗ |
| 3:8 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:9 | Aal-i-Imraan | 14 | 13 | ۚ |
| 3:10 | Aal-i-Imraan | 17 | 16 | ۖ |
| 3:11 | Aal-i-Imraan | 16 | 14 | ۚ ۗ |
| 3:12 | Aal-i-Imraan | 10 | 9 | ۚ |
| 3:13 | Aal-i-Imraan | 32 | 29 | ۖ ۚ ۗ |
| 3:14 | Aal-i-Imraan | 26 | 24 | ۗ ۖ |
| 3:15 | Aal-i-Imraan | 27 | 24 | ۞ ۚ ۗ |
| 3:18 | Aal-i-Imraan | 19 | 18 | ۚ |
| 3:19 | Aal-i-Imraan | 28 | 26 | ۗ ۗ |
| 3:20 | Aal-i-Imraan | 30 | 26 | ۗ ۚ ۖ ۗ |
| 3:24 | Aal-i-Imraan | 16 | 15 | ۖ |
| 3:26 | Aal-i-Imraan | 27 | 25 | ۖ ۖ |
| 3:27 | Aal-i-Imraan | 23 | 21 | ۖ ۖ |
| 3:28 | Aal-i-Imraan | 30 | 27 | ۖ ۗ ۗ |
| 3:29 | Aal-i-Imraan | 24 | 22 | ۗ ۗ |
| 3:30 | Aal-i-Imraan | 28 | 26 | ۗ ۗ |
| 3:31 | Aal-i-Imraan | 15 | 14 | ۗ |
| 3:32 | Aal-i-Imraan | 12 | 11 | ۖ |
| 3:33 | Aal-i-Imraan | 12 | 11 | ۞ |
| 3:34 | Aal-i-Imraan | 8 | 7 | ۗ |
| 3:35 | Aal-i-Imraan | 19 | 18 | ۖ |
| 3:36 | Aal-i-Imraan | 25 | 24 | ۖ |
| 3:37 | Aal-i-Imraan | 38 | 34 | ۖ ۖ ۖ ۖ |
| 3:38 | Aal-i-Imraan | 17 | 15 | ۖ ۖ |
| 3:40 | Aal-i-Imraan | 18 | 17 | ۖ |
| 3:41 | Aal-i-Imraan | 22 | 20 | ۖ ۗ |
| 3:44 | Aal-i-Imraan | 21 | 20 | ۚ |
| 3:47 | Aal-i-Imraan | 25 | 23 | ۖ ۚ |
| 3:49 | Aal-i-Imraan | 49 | 45 | ۖ ۖ ۖ ۚ |
| 3:50 | Aal-i-Imraan | 20 | 19 | ۚ |
| 3:51 | Aal-i-Imraan | 9 | 8 | ۗ |
| 3:52 | Aal-i-Imraan | 22 | 20 | ۞ ۖ |
| 3:54 | Aal-i-Imraan | 7 | 6 | ۖ |
| 3:55 | Aal-i-Imraan | 31 | 30 | ۖ |
| 3:57 | Aal-i-Imraan | 12 | 11 | ۗ |
| 3:59 | Aal-i-Imraan | 16 | 15 | ۖ |
| 3:62 | Aal-i-Imraan | 17 | 15 | ۚ ۚ |
| 3:64 | Aal-i-Imraan | 32 | 31 | ۚ |
| 3:65 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:66 | Aal-i-Imraan | 20 | 19 | ۚ |
| 3:68 | Aal-i-Imraan | 14 | 13 | ۗ |
| 3:73 | Aal-i-Imraan | 34 | 32 | ۗ ۗ |
| 3:74 | Aal-i-Imraan | 9 | 8 | ۗ |
| 3:75 | Aal-i-Imraan | 38 | 36 | ۞ ۗ |
| 3:80 | Aal-i-Imraan | 14 | 13 | ۗ |
| 3:81 | Aal-i-Imraan | 36 | 33 | ۚ ۖ ۚ |
| 3:86 | Aal-i-Imraan | 19 | 18 | ۚ |
| 3:91 | Aal-i-Imraan | 25 | 24 | ۗ |
| 3:92 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:93 | Aal-i-Imraan | 26 | 24 | ۞ ۗ |
| 3:95 | Aal-i-Imraan | 12 | 11 | ۗ |
| 3:97 | Aal-i-Imraan | 28 | 25 | ۖ ۗ ۚ |
| 3:99 | Aal-i-Imraan | 20 | 19 | ۗ |
| 3:101 | Aal-i-Imraan | 18 | 17 | ۗ |
| 3:103 | Aal-i-Imraan | 36 | 34 | ۚ ۗ |
| 3:104 | Aal-i-Imraan | 15 | 14 | ۚ |
| 3:105 | Aal-i-Imraan | 15 | 14 | ۚ |
| 3:106 | Aal-i-Imraan | 18 | 17 | ۚ |
| 3:108 | Aal-i-Imraan | 12 | 11 | ۗ |
| 3:109 | Aal-i-Imraan | 12 | 11 | ۚ |
| 3:110 | Aal-i-Imraan | 25 | 23 | ۗ ۚ |
| 3:111 | Aal-i-Imraan | 12 | 11 | ۖ |
| 3:112 | Aal-i-Imraan | 37 | 35 | ۚ ۚ |
| 3:113 | Aal-i-Imraan | 16 | 14 | ۞ ۗ |
| 3:115 | Aal-i-Imraan | 10 | 9 | ۗ |
| 3:116 | Aal-i-Imraan | 20 | 18 | ۖ ۚ |
| 3:117 | Aal-i-Imraan | 24 | 23 | ۚ |
| 3:118 | Aal-i-Imraan | 32 | 30 | ۚ ۖ |
| 3:119 | Aal-i-Imraan | 29 | 27 | ۚ ۗ |
| 3:120 | Aal-i-Imraan | 23 | 21 | ۖ ۗ |
| 3:121 | Aal-i-Imraan | 12 | 11 | ۗ |
| 3:122 | Aal-i-Imraan | 13 | 12 | ۗ |
| 3:123 | Aal-i-Imraan | 11 | 10 | ۖ |
| 3:125 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:126 | Aal-i-Imraan | 18 | 17 | ۗ |
| 3:129 | Aal-i-Imraan | 18 | 16 | ۚ ۚ |
| 3:130 | Aal-i-Imraan | 13 | 12 | ۖ |
| 3:133 | Aal-i-Imraan | 12 | 11 | ۞ |
| 3:134 | Aal-i-Imraan | 14 | 13 | ۗ |
| 3:136 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:140 | Aal-i-Imraan | 26 | 24 | ۚ ۗ |
| 3:144 | Aal-i-Imraan | 30 | 27 | ۚ ۚ ۗ |
| 3:145 | Aal-i-Imraan | 26 | 24 | ۗ ۚ |
| 3:146 | Aal-i-Imraan | 22 | 21 | ۗ |
| 3:148 | Aal-i-Imraan | 11 | 10 | ۗ |
| 3:150 | Aal-i-Imraan | 7 | 6 | ۖ |
| 3:151 | Aal-i-Imraan | 21 | 19 | ۖ ۚ |
| 3:152 | Aal-i-Imraan | 45 | 40 | ۖ ۚ ۚ ۖ ۗ |
| 3:153 | Aal-i-Imraan | 27 | 25 | ۞ ۗ |
| 3:154 | Aal-i-Imraan | 83 | 75 | ۖ ۖ ۗ ۗ ۖ ۗ ۖ ۗ |
| 3:155 | Aal-i-Imraan | 23 | 21 | ۖ ۗ |
| 3:156 | Aal-i-Imraan | 38 | 36 | ۗ ۗ |
| 3:159 | Aal-i-Imraan | 34 | 30 | ۖ ۖ ۖ ۚ |
| 3:160 | Aal-i-Imraan | 20 | 18 | ۖ ۗ |
| 3:161 | Aal-i-Imraan | 23 | 21 | ۚ ۚ |
| 3:162 | Aal-i-Imraan | 14 | 13 | ۚ |
| 3:163 | Aal-i-Imraan | 9 | 8 | ۗ |
| 3:165 | Aal-i-Imraan | 22 | 20 | ۖ ۗ |
| 3:167 | Aal-i-Imraan | 38 | 33 | ۚ ۖ ۗ ۚ ۗ |
| 3:168 | Aal-i-Imraan | 17 | 16 | ۗ |
| 3:169 | Aal-i-Imraan | 14 | 13 | ۚ |
| 3:171 | Aal-i-Imraan | 12 | 11 | ۞ |
| 3:172 | Aal-i-Imraan | 16 | 15 | ۚ |
| 3:174 | Aal-i-Imraan | 16 | 15 | ۗ |
| 3:176 | Aal-i-Imraan | 25 | 22 | ۚ ۗ ۖ |
| 3:178 | Aal-i-Imraan | 19 | 17 | ۚ ۚ |
| 3:179 | Aal-i-Imraan | 39 | 36 | ۗ ۖ ۚ |
| 3:180 | Aal-i-Imraan | 34 | 30 | ۖ ۖ ۗ ۗ |
| 3:181 | Aal-i-Imraan | 23 | 22 | ۘ |
| 3:183 | Aal-i-Imraan | 29 | 28 | ۗ |
| 3:185 | Aal-i-Imraan | 26 | 23 | ۗ ۖ ۗ |
| 3:186 | Aal-i-Imraan | 26 | 24 | ۞ ۚ |
| 3:187 | Aal-i-Imraan | 22 | 21 | ۖ |
| 3:188 | Aal-i-Imraan | 21 | 20 | ۖ |
| 3:189 | Aal-i-Imraan | 10 | 9 | ۗ |
| 3:192 | Aal-i-Imraan | 12 | 11 | ۖ |
| 3:193 | Aal-i-Imraan | 21 | 20 | ۚ |
| 3:194 | Aal-i-Imraan | 15 | 14 | ۗ |
| 3:195 | Aal-i-Imraan | 46 | 43 | ۖ ۖ ۗ |
| 3:197 | Aal-i-Imraan | 8 | 7 | ۚ |
| 3:198 | Aal-i-Imraan | 22 | 21 | ۗ |
| 3:199 | Aal-i-Imraan | 32 | 30 | ۗ ۗ |
| 4:1 | An-Nisaa | 30 | 28 | ۚ ۚ |
| 4:2 | An-Nisaa | 19 | 16 | ۖ ۖ ۚ |
| 4:3 | An-Nisaa | 30 | 28 | ۖ ۚ |
| 4:4 | An-Nisaa | 15 | 14 | ۚ |
| 4:6 | An-Nisaa | 42 | 37 | ۖ ۚ ۖ ۚ ۚ |
| 4:7 | An-Nisaa | 20 | 19 | ۚ |
| 4:10 | An-Nisaa | 14 | 13 | ۖ |
| 4:11 | An-Nisaa | 81 | 71 | ۖ ۚ ۖ ۚ ۚ ۚ ۚ ۗ ۚ ۗ |
| 4:12 | An-Nisaa | 99 | 88 | ۞ ۚ ۚ ۚ ۚ ۚ ۗ ۚ ۚ ۚ ۗ |
| 4:13 | An-Nisaa | 20 | 18 | ۚ ۚ |
| 4:15 | An-Nisaa | 23 | 22 | ۖ |
| 4:16 | An-Nisaa | 16 | 14 | ۖ ۗ |
| 4:17 | An-Nisaa | 21 | 20 | ۗ |
| 4:18 | An-Nisaa | 25 | 24 | ۚ |
| 4:19 | An-Nisaa | 37 | 34 | ۖ ۚ ۚ |
| 4:20 | An-Nisaa | 18 | 17 | ۚ |
| 4:22 | An-Nisaa | 18 | 17 | ۚ |
| 4:23 | An-Nisaa | 55 | 54 | ۗ |
| 4:24 | An-Nisaa | 48 | 42 | ۞ ۖ ۚ ۚ ۚ ۚ |
| 4:25 | An-Nisaa | 65 | 58 | ۚ ۚ ۚ ۚ ۚ ۚ ۗ |
| 4:26 | An-Nisaa | 15 | 14 | ۗ |
| 4:28 | An-Nisaa | 9 | 8 | ۚ |
| 4:29 | An-Nisaa | 25 | 23 | ۚ ۚ |
| 4:30 | An-Nisaa | 14 | 13 | ۚ |
| 4:32 | An-Nisaa | 31 | 27 | ۚ ۖ ۚ ۗ |
| 4:33 | An-Nisaa | 21 | 19 | ۚ ۚ |
| 4:34 | An-Nisaa | 44 | 40 | ۚ ۚ ۖ ۗ |
| 4:35 | An-Nisaa | 23 | 22 | ۗ |
| 4:36 | An-Nisaa | 35 | 32 | ۞ ۖ ۗ |
| 4:37 | An-Nisaa | 16 | 15 | ۗ |
| 4:38 | An-Nisaa | 19 | 18 | ۗ |
| 4:39 | An-Nisaa | 16 | 15 | ۚ |
| 4:40 | An-Nisaa | 16 | 15 | ۖ |
| 4:43 | An-Nisaa | 50 | 48 | ۚ ۗ |
| 4:45 | An-Nisaa | 10 | 9 | ۚ |
| 4:46 | An-Nisaa | 39 | 38 | ۚ |
| 4:47 | An-Nisaa | 29 | 28 | ۚ |
| 4:48 | An-Nisaa | 21 | 20 | ۚ |
| 4:49 | An-Nisaa | 15 | 14 | ۚ |
| 4:50 | An-Nisaa | 11 | 10 | ۖ |
| 4:52 | An-Nisaa | 12 | 11 | ۖ |
| 4:54 | An-Nisaa | 19 | 18 | ۖ |
| 4:55 | An-Nisaa | 12 | 11 | ۚ |
| 4:56 | An-Nisaa | 21 | 20 | ۗ |
| 4:57 | An-Nisaa | 22 | 20 | ۖ ۖ |
| 4:58 | An-Nisaa | 28 | 25 | ۞ ۚ ۗ |
| 4:59 | An-Nisaa | 30 | 28 | ۖ ۚ |
| 4:64 | An-Nisaa | 24 | 23 | ۚ |
| 4:66 | An-Nisaa | 28 | 27 | ۖ |
| 4:69 | An-Nisaa | 19 | 18 | ۚ |
| 4:70 | An-Nisaa | 8 | 7 | ۚ |
| 4:74 | An-Nisaa | 23 | 21 | ۞ ۚ |
| 4:76 | An-Nisaa | 22 | 20 | ۖ ۖ |
| 4:77 | An-Nisaa | 50 | 48 | ۚ ۗ |
| 4:78 | An-Nisaa | 40 | 36 | ۗ ۖ ۚ ۖ |
| 4:79 | An-Nisaa | 21 | 18 | ۖ ۚ ۚ |
| 4:80 | An-Nisaa | 13 | 12 | ۖ |
| 4:81 | An-Nisaa | 27 | 24 | ۖ ۖ ۚ |
| 4:82 | An-Nisaa | 14 | 13 | ۚ |
| 4:83 | An-Nisaa | 32 | 30 | ۖ ۗ |
| 4:84 | An-Nisaa | 25 | 22 | ۚ ۖ ۚ |
| 4:85 | An-Nisaa | 24 | 22 | ۖ ۗ |
| 4:86 | An-Nisaa | 16 | 15 | ۗ |
| 4:87 | An-Nisaa | 19 | 17 | ۚ ۗ |
| 4:88 | An-Nisaa | 25 | 22 | ۞ ۚ ۖ |
| 4:89 | An-Nisaa | 31 | 28 | ۖ ۚ ۖ |
| 4:90 | An-Nisaa | 38 | 36 | ۚ ۚ |
| 4:91 | An-Nisaa | 34 | 32 | ۚ ۚ |
| 4:92 | An-Nisaa | 65 | 60 | ۚ ۚ ۖ ۖ ۗ |
| 4:94 | An-Nisaa | 41 | 39 | ۚ ۚ |
| 4:95 | An-Nisaa | 36 | 33 | ۚ ۚ ۚ |
| 4:96 | An-Nisaa | 9 | 8 | ۚ |
| 4:97 | An-Nisaa | 31 | 27 | ۖ ۚ ۚ ۖ |
| 4:99 | An-Nisaa | 11 | 10 | ۚ |
| 4:100 | An-Nisaa | 34 | 31 | ۞ ۚ ۗ |
| 4:101 | An-Nisaa | 24 | 23 | ۚ |
| 4:102 | An-Nisaa | 66 | 62 | ۗ ۚ ۖ ۗ |
| 4:103 | An-Nisaa | 22 | 20 | ۚ ۚ |
| 4:104 | An-Nisaa | 25 | 22 | ۖ ۖ ۗ |
| 4:105 | An-Nisaa | 16 | 15 | ۚ |
| 4:106 | An-Nisaa | 8 | 7 | ۖ |
| 4:107 | An-Nisaa | 15 | 14 | ۚ |
| 4:108 | An-Nisaa | 22 | 21 | ۚ |
| 4:111 | An-Nisaa | 12 | 11 | ۚ |
| 4:113 | An-Nisaa | 36 | 33 | ۖ ۚ ۚ |
| 4:114 | An-Nisaa | 28 | 26 | ۞ ۚ |
| 4:115 | An-Nisaa | 21 | 20 | ۖ |
| 4:116 | An-Nisaa | 21 | 20 | ۚ |
| 4:118 | An-Nisaa | 9 | 8 | ۘ |
| 4:119 | An-Nisaa | 22 | 21 | ۚ |
| 4:120 | An-Nisaa | 8 | 7 | ۖ |
| 4:122 | An-Nisaa | 23 | 21 | ۖ ۚ |
| 4:123 | An-Nisaa | 21 | 20 | ۗ |
| 4:125 | An-Nisaa | 18 | 17 | ۗ |
| 4:126 | An-Nisaa | 13 | 12 | ۚ |
| 4:127 | An-Nisaa | 42 | 40 | ۖ ۚ |
| 4:128 | An-Nisaa | 32 | 29 | ۚ ۗ ۚ |
| 4:129 | An-Nisaa | 24 | 22 | ۖ ۚ |
| 4:130 | An-Nisaa | 12 | 11 | ۚ |
| 4:131 | An-Nisaa | 35 | 32 | ۗ ۚ ۚ |
| 4:132 | An-Nisaa | 11 | 10 | ۚ |
| 4:133 | An-Nisaa | 13 | 12 | ۚ |
| 4:134 | An-Nisaa | 15 | 14 | ۚ |
| 4:135 | An-Nisaa | 41 | 37 | ۞ ۚ ۖ ۚ |
| 4:136 | An-Nisaa | 29 | 28 | ۚ |
| 4:139 | An-Nisaa | 15 | 14 | ۚ |
| 4:140 | An-Nisaa | 35 | 33 | ۚ ۗ |
| 4:141 | An-Nisaa | 38 | 36 | ۚ ۗ |
| 4:143 | An-Nisaa | 17 | 16 | ۚ |
| 4:144 | An-Nisaa | 18 | 17 | ۚ |
| 4:146 | An-Nisaa | 19 | 18 | ۖ |
| 4:147 | An-Nisaa | 12 | 11 | ۚ |
| 4:148 | An-Nisaa | 16 | 14 | ۞ ۚ |
| 4:151 | An-Nisaa | 9 | 8 | ۚ |
| 4:152 | An-Nisaa | 18 | 17 | ۗ |
| 4:153 | An-Nisaa | 40 | 37 | ۚ ۚ ۚ |
| 4:155 | An-Nisaa | 23 | 22 | ۚ |
| 4:157 | An-Nisaa | 37 | 34 | ۚ ۚ ۚ |
| 4:158 | An-Nisaa | 9 | 8 | ۚ |
| 4:159 | An-Nisaa | 15 | 14 | ۖ |
| 4:161 | An-Nisaa | 15 | 14 | ۚ |
| 4:162 | An-Nisaa | 28 | 26 | ۚ ۚ |
| 4:163 | An-Nisaa | 28 | 25 | ۞ ۚ ۚ |
| 4:164 | An-Nisaa | 15 | 14 | ۚ |
| 4:165 | An-Nisaa | 16 | 15 | ۚ |
| 4:166 | An-Nisaa | 16 | 13 | ۖ ۖ ۚ |
| 4:169 | An-Nisaa | 12 | 11 | ۚ |
| 4:170 | An-Nisaa | 25 | 23 | ۚ ۚ |
| 4:171 | An-Nisaa | 61 | 53 | ۚ ۖ ۖ ۚ ۚ ۖ ۘ ۗ |
| 4:172 | An-Nisaa | 19 | 18 | ۚ |
| 4:173 | An-Nisaa | 27 | 26 | ۖ |
| 4:176 | An-Nisaa | 56 | 50 | ۚ ۚ ۚ ۚ ۗ ۗ |
| 5:1 | Al-Maaida | 25 | 23 | ۚ ۗ |
| 5:2 | Al-Maaida | 58 | 52 | ۚ ۚ ۘ ۖ ۚ ۖ |
| 5:3 | Al-Maaida | 66 | 61 | ۚ ۗ ۚ ۚ ۙ |
| 5:4 | Al-Maaida | 36 | 31 | ۖ ۙ ۖ ۖ ۚ |
| 5:5 | Al-Maaida | 46 | 43 | ۖ ۖ ۗ |
| 5:6 | Al-Maaida | 64 | 61 | ۚ ۚ ۚ |
| 5:7 | Al-Maaida | 21 | 19 | ۖ ۚ |
| 5:8 | Al-Maaida | 30 | 26 | ۖ ۚ ۖ ۚ |
| 5:9 | Al-Maaida | 11 | 10 | ۙ |
| 5:11 | Al-Maaida | 25 | 23 | ۖ ۚ |
| 5:12 | Al-Maaida | 49 | 45 | ۞ ۖ ۖ ۚ |
| 5:13 | Al-Maaida | 37 | 32 | ۖ ۙ ۚ ۖ ۚ |
| 5:14 | Al-Maaida | 26 | 25 | ۚ |
| 5:15 | Al-Maaida | 24 | 23 | ۚ |
| 5:17 | Al-Maaida | 46 | 42 | ۚ ۗ ۚ ۚ |
| 5:18 | Al-Maaida | 35 | 30 | ۚ ۖ ۚ ۚ ۖ |
| 5:19 | Al-Maaida | 30 | 28 | ۖ ۗ |
| 5:23 | Al-Maaida | 22 | 21 | ۚ |
| 5:24 | Al-Maaida | 17 | 16 | ۖ |
| 5:25 | Al-Maaida | 14 | 13 | ۖ |
| 5:26 | Al-Maaida | 17 | 14 | ۛ ۛ ۚ |
| 5:27 | Al-Maaida | 26 | 24 | ۞ ۖ |
| 5:28 | Al-Maaida | 17 | 16 | ۖ |
| 5:29 | Al-Maaida | 14 | 13 | ۚ |
| 5:31 | Al-Maaida | 27 | 25 | ۚ ۖ |
| 5:32 | Al-Maaida | 41 | 40 | ۚ |
| 5:33 | Al-Maaida | 36 | 34 | ۚ ۖ |
| 5:34 | Al-Maaida | 14 | 13 | ۖ |
| 5:36 | Al-Maaida | 25 | 24 | ۖ |
| 5:37 | Al-Maaida | 13 | 12 | ۖ |
| 5:38 | Al-Maaida | 14 | 13 | ۗ |
| 5:39 | Al-Maaida | 15 | 14 | ۗ |
| 5:40 | Al-Maaida | 20 | 19 | ۗ |
| 5:41 | Al-Maaida | 76 | 67 | ۞ ۛ ۛ ۖ ۖ ۚ ۚ ۚ ۖ |
| 5:42 | Al-Maaida | 30 | 26 | ۚ ۖ ۖ ۚ |
| 5:43 | Al-Maaida | 16 | 15 | ۚ |
| 5:44 | Al-Maaida | 44 | 41 | ۚ ۚ ۚ |
| 5:45 | Al-Maaida | 33 | 31 | ۚ ۚ |
| 5:46 | Al-Maaida | 27 | 26 | ۖ |
| 5:47 | Al-Maaida | 17 | 16 | ۚ |
| 5:48 | Al-Maaida | 57 | 51 | ۖ ۖ ۚ ۚ ۖ ۚ |
| 5:49 | Al-Maaida | 35 | 33 | ۖ ۗ |
| 5:50 | Al-Maaida | 11 | 10 | ۚ |
| 5:51 | Al-Maaida | 26 | 22 | ۞ ۘ ۚ ۗ |
| 5:52 | Al-Maaida | 29 | 28 | ۚ |
| 5:53 | Al-Maaida | 17 | 15 | ۙ ۚ |
| 5:54 | Al-Maaida | 39 | 37 | ۚ ۚ |
| 5:57 | Al-Maaida | 24 | 23 | ۚ |
| 5:58 | Al-Maaida | 13 | 12 | ۚ |
| 5:60 | Al-Maaida | 29 | 27 | ۚ ۚ |
| 5:61 | Al-Maaida | 17 | 16 | ۚ |
| 5:62 | Al-Maaida | 14 | 13 | ۚ |
| 5:63 | Al-Maaida | 14 | 13 | ۚ |
| 5:64 | Al-Maaida | 54 | 47 | ۚ ۘ ۚ ۚ ۚ ۚ ۚ |
| 5:66 | Al-Maaida | 26 | 24 | ۚ ۖ |
| 5:67 | Al-Maaida | 28 | 24 | ۞ ۖ ۚ ۗ |
| 5:68 | Al-Maaida | 32 | 30 | ۗ ۖ |
| 5:70 | Al-Maaida | 20 | 19 | ۖ |
| 5:71 | Al-Maaida | 20 | 19 | ۚ |
| 5:72 | Al-Maaida | 36 | 33 | ۖ ۖ ۖ |
| 5:73 | Al-Maaida | 27 | 25 | ۘ ۚ |
| 5:74 | Al-Maaida | 9 | 8 | ۚ |
| 5:75 | Al-Maaida | 27 | 25 | ۖ ۗ |
| 5:76 | Al-Maaida | 17 | 16 | ۚ |
| 5:78 | Al-Maaida | 18 | 17 | ۚ |
| 5:79 | Al-Maaida | 11 | 10 | ۚ |
| 5:80 | Al-Maaida | 20 | 19 | ۚ |
| 5:82 | Al-Maaida | 29 | 26 | ۞ ۖ ۚ |
| 5:83 | Al-Maaida | 22 | 21 | ۖ |
| 5:85 | Al-Maaida | 15 | 14 | ۚ |
| 5:87 | Al-Maaida | 18 | 17 | ۚ |
| 5:88 | Al-Maaida | 13 | 12 | ۚ |
| 5:89 | Al-Maaida | 50 | 45 | ۖ ۖ ۚ ۚ ۚ |
| 5:91 | Al-Maaida | 21 | 20 | ۖ |
| 5:92 | Al-Maaida | 14 | 13 | ۚ |
| 5:93 | Al-Maaida | 25 | 24 | ۗ |
| 5:94 | Al-Maaida | 24 | 23 | ۚ |
| 5:95 | Al-Maaida | 54 | 50 | ۚ ۗ ۚ ۗ |
| 5:96 | Al-Maaida | 22 | 20 | ۖ ۗ |
| 5:97 | Al-Maaida | 29 | 27 | ۞ ۚ |
| 5:99 | Al-Maaida | 12 | 11 | ۗ |
| 5:100 | Al-Maaida | 16 | 15 | ۚ |
| 5:101 | Al-Maaida | 26 | 25 | ۗ |
| 5:103 | Al-Maaida | 23 | 21 | ۙ ۖ |
| 5:104 | Al-Maaida | 25 | 24 | ۚ |
| 5:105 | Al-Maaida | 21 | 19 | ۖ ۚ |
| 5:106 | Al-Maaida | 53 | 51 | ۚ ۙ |
| 5:108 | Al-Maaida | 24 | 22 | ۗ ۗ |
| 5:109 | Al-Maaida | 18 | 15 | ۞ ۖ ۖ |
| 5:110 | Al-Maaida | 68 | 63 | ۖ ۖ ۖ ۖ ۖ |
| 5:112 | Al-Maaida | 22 | 21 | ۖ |
| 5:114 | Al-Maaida | 23 | 22 | ۖ |
| 5:115 | Al-Maaida | 18 | 17 | ۖ |
| 5:116 | Al-Maaida | 48 | 44 | ۖ ۚ ۚ ۚ |
| 5:117 | Al-Maaida | 32 | 29 | ۚ ۖ ۚ |
| 5:118 | Al-Maaida | 12 | 11 | ۖ |
| 5:119 | Al-Maaida | 27 | 24 | ۚ ۚ ۚ |
| 5:120 | Al-Maaida | 12 | 11 | ۚ |
| 6:1 | Al-An'aam | 15 | 14 | ۖ |
| 6:2 | Al-An'aam | 16 | 14 | ۖ ۖ |
| 6:3 | Al-An'aam | 13 | 12 | ۖ |
| 6:5 | Al-An'aam | 13 | 12 | ۖ |
| 6:8 | Al-An'aam | 14 | 13 | ۖ |
| 6:12 | Al-An'aam | 29 | 25 | ۖ ۚ ۚ ۚ |
| 6:13 | Al-An'aam | 11 | 9 | ۞ ۚ |
| 6:14 | Al-An'aam | 26 | 24 | ۗ ۖ |
| 6:16 | Al-An'aam | 10 | 9 | ۚ |
| 6:17 | Al-An'aam | 18 | 17 | ۖ |
| 6:18 | Al-An'aam | 8 | 7 | ۚ |
| 6:19 | Al-An'aam | 43 | 37 | ۖ ۖ ۚ ۚ ۚ ۚ |
| 6:20 | Al-An'aam | 14 | 13 | ۘ |
| 6:21 | Al-An'aam | 15 | 14 | ۗ |
| 6:24 | Al-An'aam | 11 | 10 | ۚ |
| 6:25 | Al-An'aam | 35 | 32 | ۖ ۚ ۚ |
| 6:26 | Al-An'aam | 12 | 11 | ۖ |
| 6:28 | Al-An'aam | 17 | 16 | ۖ |
| 6:30 | Al-An'aam | 22 | 19 | ۚ ۚ ۚ |
| 6:31 | Al-An'aam | 28 | 26 | ۖ ۚ |
| 6:32 | Al-An'aam | 15 | 13 | ۖ ۗ |
| 6:33 | Al-An'aam | 15 | 14 | ۖ |
| 6:34 | Al-An'aam | 24 | 22 | ۚ ۚ |
| 6:35 | Al-An'aam | 30 | 28 | ۚ ۚ |
| 6:36 | Al-An'aam | 12 | 10 | ۞ ۘ |
| 6:37 | Al-An'aam | 20 | 19 | ۚ |
| 6:38 | Al-An'aam | 24 | 22 | ۚ ۚ |
| 6:39 | Al-An'aam | 18 | 17 | ۗ |
| 6:45 | Al-An'aam | 10 | 9 | ۚ |
| 6:46 | Al-An'aam | 24 | 23 | ۗ |
| 6:48 | Al-An'aam | 16 | 15 | ۖ |
| 6:50 | Al-An'aam | 31 | 28 | ۖ ۚ ۚ |
| 6:51 | Al-An'aam | 18 | 17 | ۙ |
| 6:52 | Al-An'aam | 26 | 25 | ۖ |
| 6:53 | Al-An'aam | 16 | 15 | ۗ |
| 6:54 | Al-An'aam | 29 | 27 | ۖ ۖ |
| 6:56 | Al-An'aam | 23 | 21 | ۚ ۙ |
| 6:57 | Al-An'aam | 26 | 22 | ۚ ۚ ۖ ۖ |
| 6:58 | Al-An'aam | 15 | 14 | ۗ |
| 6:59 | Al-An'aam | 34 | 31 | ۞ ۚ ۚ |
| 6:60 | Al-An'aam | 23 | 22 | ۖ |
| 6:61 | Al-An'aam | 18 | 17 | ۖ |
| 6:62 | Al-An'aam | 13 | 12 | ۚ |
| 6:65 | Al-An'aam | 28 | 27 | ۗ |
| 6:66 | Al-An'aam | 10 | 9 | ۚ |
| 6:67 | Al-An'aam | 6 | 5 | ۚ |
| 6:68 | Al-An'aam | 24 | 23 | ۚ |
| 6:70 | Al-An'aam | 48 | 45 | ۚ ۗ ۖ |
| 6:71 | Al-An'aam | 41 | 39 | ۗ ۖ |
| 6:72 | Al-An'aam | 9 | 8 | ۚ |
| 6:73 | Al-An'aam | 29 | 24 | ۖ ۚ ۚ ۚ ۚ |
| 6:74 | Al-An'aam | 16 | 14 | ۞ ۖ |
| 6:76 | Al-An'aam | 17 | 15 | ۖ ۖ |
| 6:77 | Al-An'aam | 19 | 18 | ۖ |
| 6:78 | Al-An'aam | 18 | 17 | ۖ |
| 6:79 | Al-An'aam | 13 | 12 | ۖ |
| 6:80 | Al-An'aam | 29 | 25 | ۚ ۚ ۗ ۗ |
| 6:81 | Al-An'aam | 24 | 22 | ۚ ۖ |
| 6:83 | Al-An'aam | 16 | 14 | ۚ ۗ |
| 6:84 | Al-An'aam | 25 | 21 | ۚ ۚ ۖ ۚ |
| 6:85 | Al-An'aam | 8 | 7 | ۖ |
| 6:86 | Al-An'aam | 9 | 8 | ۚ |
| 6:87 | Al-An'aam | 10 | 9 | ۖ |
| 6:88 | Al-An'aam | 17 | 16 | ۚ |
| 6:89 | Al-An'aam | 18 | 17 | ۚ |
| 6:90 | Al-An'aam | 19 | 16 | ۖ ۗ ۖ |
| 6:91 | Al-An'aam | 49 | 44 | ۗ ۖ ۖ ۖ ۖ |
| 6:92 | Al-An'aam | 24 | 22 | ۚ ۖ |
| 6:93 | Al-An'aam | 51 | 49 | ۗ ۖ |
| 6:94 | Al-An'aam | 31 | 29 | ۖ ۚ |
| 6:95 | Al-An'aam | 21 | 17 | ۞ ۖ ۚ ۖ |
| 6:96 | Al-An'aam | 13 | 12 | ۚ |
| 6:97 | Al-An'aam | 17 | 16 | ۗ |
| 6:98 | Al-An'aam | 14 | 13 | ۗ |
| 6:99 | Al-An'aam | 46 | 44 | ۗ ۚ |
| 6:100 | Al-An'aam | 17 | 15 | ۖ ۚ |
| 6:101 | Al-An'aam | 21 | 18 | ۖ ۖ ۖ |
| 6:102 | Al-An'aam | 19 | 16 | ۖ ۖ ۚ |
| 6:103 | Al-An'aam | 10 | 9 | ۖ |
| 6:104 | Al-An'aam | 18 | 15 | ۖ ۖ ۚ |
| 6:106 | Al-An'aam | 15 | 13 | ۖ ۖ |
| 6:107 | Al-An'aam | 15 | 13 | ۗ ۖ |
| 6:108 | Al-An'aam | 26 | 25 | ۗ |
| 6:109 | Al-An'aam | 23 | 21 | ۚ ۖ |
| 6:111 | Al-An'aam | 23 | 22 | ۞ |
| 6:112 | Al-An'aam | 25 | 23 | ۚ ۖ |
| 6:114 | Al-An'aam | 25 | 23 | ۚ ۖ |
| 6:115 | Al-An'aam | 13 | 11 | ۚ ۚ |
| 6:116 | Al-An'aam | 19 | 18 | ۚ |
| 6:117 | Al-An'aam | 12 | 11 | ۖ |
| 6:119 | Al-An'aam | 32 | 30 | ۗ ۗ |
| 6:120 | Al-An'aam | 13 | 12 | ۚ |
| 6:121 | Al-An'aam | 22 | 20 | ۗ ۖ |
| 6:122 | Al-An'aam | 25 | 24 | ۚ |
| 6:123 | Al-An'aam | 16 | 15 | ۖ |
| 6:124 | Al-An'aam | 31 | 29 | ۘ ۗ |
| 6:125 | Al-An'aam | 30 | 28 | ۖ ۚ |
| 6:126 | Al-An'aam | 10 | 9 | ۗ |
| 6:127 | Al-An'aam | 12 | 10 | ۞ ۖ |
| 6:128 | Al-An'aam | 38 | 35 | ۖ ۚ ۗ |
| 6:130 | Al-An'aam | 29 | 27 | ۚ ۖ |
| 6:132 | Al-An'aam | 10 | 9 | ۚ |
| 6:133 | Al-An'aam | 19 | 18 | ۚ |
| 6:134 | Al-An'aam | 8 | 7 | ۖ |
| 6:135 | Al-An'aam | 20 | 18 | ۖ ۗ |
| 6:136 | Al-An'aam | 34 | 31 | ۖ ۖ ۗ |
| 6:137 | Al-An'aam | 22 | 20 | ۖ ۖ |
| 6:138 | Al-An'aam | 27 | 26 | ۚ |
| 6:139 | Al-An'aam | 25 | 22 | ۖ ۚ ۚ |
| 6:140 | Al-An'aam | 21 | 20 | ۚ |
| 6:141 | Al-An'aam | 35 | 31 | ۞ ۚ ۖ ۚ |
| 6:142 | Al-An'aam | 18 | 16 | ۚ ۚ |
| 6:143 | Al-An'aam | 26 | 23 | ۖ ۗ ۖ |
| 6:144 | Al-An'aam | 44 | 40 | ۗ ۖ ۚ ۗ |
| 6:145 | Al-An'aam | 40 | 39 | ۚ |
| 6:146 | Al-An'aam | 31 | 28 | ۖ ۚ ۖ |
| 6:148 | Al-An'aam | 40 | 37 | ۚ ۗ ۖ |
| 6:149 | Al-An'aam | 9 | 8 | ۖ |
| 6:150 | Al-An'aam | 29 | 27 | ۖ ۚ |
| 6:151 | Al-An'aam | 50 | 42 | ۞ ۖ ۖ ۖ ۖ ۖ ۖ ۚ |
| 6:152 | Al-An'aam | 40 | 35 | ۖ ۖ ۖ ۖ ۚ |
| 6:153 | Al-An'aam | 19 | 17 | ۖ ۚ |
| 6:157 | Al-An'aam | 38 | 35 | ۚ ۚ ۗ |
| 6:158 | Al-An'aam | 39 | 37 | ۗ ۗ |
| 6:159 | Al-An'aam | 20 | 19 | ۚ |
| 6:160 | Al-An'aam | 17 | 16 | ۖ |
| 6:161 | Al-An'aam | 17 | 16 | ۚ |
| 6:163 | Al-An'aam | 9 | 8 | ۖ |
| 6:164 | Al-An'aam | 32 | 29 | ۚ ۚ ۚ |
| 6:165 | Al-An'aam | 22 | 21 | ۗ |
| 7:3 | Al-A'raaf | 15 | 14 | ۗ |
| 7:7 | Al-A'raaf | 7 | 6 | ۖ |
| 7:8 | Al-A'raaf | 10 | 9 | ۚ |
| 7:10 | Al-A'raaf | 12 | 11 | ۗ |
| 7:12 | Al-A'raaf | 18 | 17 | ۖ |
| 7:17 | Al-A'raaf | 16 | 15 | ۖ |
| 7:18 | Al-A'raaf | 13 | 12 | ۖ |
| 7:22 | Al-A'raaf | 30 | 28 | ۚ ۖ |
| 7:24 | Al-A'raaf | 13 | 12 | ۖ |
| 7:26 | Al-A'raaf | 21 | 19 | ۖ ۚ |
| 7:27 | Al-A'raaf | 32 | 30 | ۗ ۗ |
| 7:28 | Al-A'raaf | 24 | 22 | ۗ ۖ |
| 7:29 | Al-A'raaf | 18 | 16 | ۖ ۚ |
| 7:30 | Al-A'raaf | 17 | 16 | ۗ |
| 7:31 | Al-A'raaf | 17 | 15 | ۞ ۚ |
| 7:32 | Al-A'raaf | 28 | 26 | ۚ ۗ |
| 7:34 | Al-A'raaf | 13 | 11 | ۖ ۖ |
| 7:35 | Al-A'raaf | 19 | 18 | ۙ |
| 7:36 | Al-A'raaf | 12 | 11 | ۖ |
| 7:37 | Al-A'raaf | 40 | 37 | ۚ ۖ ۖ |
| 7:38 | Al-A'raaf | 43 | 40 | ۖ ۖ ۖ |
| 7:40 | Al-A'raaf | 24 | 23 | ۚ |
| 7:41 | Al-A'raaf | 11 | 10 | ۚ |
| 7:42 | Al-A'raaf | 16 | 15 | ۖ |
| 7:43 | Al-A'raaf | 39 | 36 | ۖ ۖ ۖ |
| 7:44 | Al-A'raaf | 30 | 28 | ۖ ۚ |
| 7:46 | Al-A'raaf | 21 | 18 | ۚ ۚ ۚ |
| 7:47 | Al-A'raaf | 14 | 13 | ۞ |
| 7:49 | Al-A'raaf | 16 | 15 | ۚ |
| 7:50 | Al-A'raaf | 21 | 20 | ۚ |
| 7:51 | Al-A'raaf | 20 | 19 | ۚ |
| 7:53 | Al-A'raaf | 40 | 38 | ۚ ۚ |
| 7:54 | Al-A'raaf | 34 | 32 | ۗ ۗ |
| 7:55 | Al-A'raaf | 9 | 8 | ۚ |
| 7:56 | Al-A'raaf | 16 | 15 | ۚ |
| 7:57 | Al-A'raaf | 31 | 29 | ۖ ۚ |
| 7:58 | Al-A'raaf | 19 | 17 | ۖ ۚ |
| 7:64 | Al-A'raaf | 15 | 14 | ۚ |
| 7:65 | Al-A'raaf | 18 | 15 | ۞ ۗ ۚ |
| 7:69 | Al-A'raaf | 29 | 27 | ۚ ۖ |
| 7:70 | Al-A'raaf | 18 | 17 | ۖ |
| 7:71 | Al-A'raaf | 27 | 25 | ۖ ۚ |
| 7:72 | Al-A'raaf | 14 | 13 | ۖ |
| 7:73 | Al-A'raaf | 39 | 34 | ۗ ۖ ۖ ۖ ۖ |
| 7:74 | Al-A'raaf | 26 | 25 | ۖ |
| 7:75 | Al-A'raaf | 24 | 23 | ۚ |
| 7:81 | Al-A'raaf | 12 | 11 | ۚ |
| 7:82 | Al-A'raaf | 14 | 13 | ۖ |
| 7:84 | Al-A'raaf | 9 | 8 | ۖ |
| 7:85 | Al-A'raaf | 41 | 37 | ۗ ۖ ۖ ۚ |
| 7:86 | Al-A'raaf | 26 | 24 | ۚ ۖ |
| 7:87 | Al-A'raaf | 20 | 19 | ۚ |
| 7:88 | Al-A'raaf | 23 | 21 | ۞ ۚ |
| 7:89 | Al-A'raaf | 46 | 42 | ۚ ۚ ۚ ۚ |
| 7:92 | Al-A'raaf | 14 | 13 | ۚ |
| 7:93 | Al-A'raaf | 16 | 15 | ۖ |
| 7:99 | Al-A'raaf | 11 | 10 | ۚ |
| 7:100 | Al-A'raaf | 20 | 19 | ۚ |
| 7:101 | Al-A'raaf | 25 | 23 | ۚ ۚ |
| 7:102 | Al-A'raaf | 10 | 9 | ۖ |
| 7:103 | Al-A'raaf | 17 | 16 | ۖ |
| 7:105 | Al-A'raaf | 19 | 18 | ۚ |
| 7:110 | Al-A'raaf | 8 | 7 | ۖ |
| 7:116 | Al-A'raaf | 12 | 11 | ۖ |
| 7:117 | Al-A'raaf | 13 | 11 | ۞ ۖ |
| 7:123 | Al-A'raaf | 21 | 19 | ۖ ۖ |
| 7:126 | Al-A'raaf | 17 | 16 | ۚ |
| 7:127 | Al-A'raaf | 22 | 21 | ۚ |
| 7:128 | Al-A'raaf | 18 | 16 | ۖ ۖ |
| 7:129 | Al-A'raaf | 23 | 22 | ۚ |
| 7:131 | Al-A'raaf | 24 | 22 | ۖ ۗ |
| 7:134 | Al-A'raaf | 23 | 22 | ۖ |
| 7:137 | Al-A'raaf | 31 | 29 | ۖ ۖ |
| 7:138 | Al-A'raaf | 25 | 23 | ۚ ۚ |
| 7:141 | Al-A'raaf | 20 | 18 | ۖ ۚ |
| 7:142 | Al-A'raaf | 25 | 23 | ۞ ۚ |
| 7:143 | Al-A'raaf | 44 | 41 | ۚ ۚ ۚ |
| 7:145 | Al-A'raaf | 21 | 20 | ۚ |
| 7:146 | Al-A'raaf | 37 | 36 | ۚ |
| 7:147 | Al-A'raaf | 14 | 13 | ۚ |
| 7:148 | Al-A'raaf | 24 | 22 | ۚ ۘ |
| 7:150 | Al-A'raaf | 42 | 39 | ۖ ۖ ۚ |
| 7:151 | Al-A'raaf | 12 | 11 | ۖ |
| 7:152 | Al-A'raaf | 16 | 15 | ۚ |
| 7:154 | Al-A'raaf | 16 | 15 | ۖ |
| 7:155 | Al-A'raaf | 46 | 41 | ۖ ۖ ۖ ۖ ۖ |
| 7:156 | Al-A'raaf | 34 | 30 | ۞ ۚ ۖ ۚ |
| 7:157 | Al-A'raaf | 45 | 43 | ۚ ۙ |
| 7:158 | Al-A'raaf | 33 | 31 | ۖ ۖ |
| 7:160 | Al-A'raaf | 49 | 43 | ۚ ۖ ۖ ۚ ۖ ۚ |
| 7:161 | Al-A'raaf | 21 | 20 | ۚ |
| 7:163 | Al-A'raaf | 29 | 27 | ۙ ۚ |
| 7:164 | Al-A'raaf | 21 | 19 | ۙ ۖ |
| 7:167 | Al-A'raaf | 21 | 19 | ۗ ۖ |
| 7:168 | Al-A'raaf | 16 | 14 | ۖ ۖ |
| 7:169 | Al-A'raaf | 43 | 40 | ۚ ۗ ۗ |
| 7:171 | Al-A'raaf | 20 | 19 | ۞ |
| 7:172 | Al-A'raaf | 29 | 26 | ۖ ۛ ۛ |
| 7:173 | Al-A'raaf | 16 | 15 | ۖ |
| 7:176 | Al-A'raaf | 33 | 30 | ۚ ۚ ۚ |
| 7:178 | Al-A'raaf | 11 | 10 | ۖ |
| 7:179 | Al-A'raaf | 33 | 30 | ۖ ۚ ۚ |
| 7:180 | Al-A'raaf | 16 | 14 | ۖ ۚ |
| 7:183 | Al-A'raaf | 6 | 5 | ۚ |
| 7:184 | Al-A'raaf | 13 | 11 | ۗ ۚ |
| 7:185 | Al-A'raaf | 23 | 22 | ۖ |
| 7:186 | Al-A'raaf | 11 | 10 | ۚ |
| 7:187 | Al-A'raaf | 43 | 37 | ۖ ۖ ۚ ۚ ۗ ۖ |
| 7:188 | Al-A'raaf | 30 | 28 | ۚ ۚ |
| 7:189 | Al-A'raaf | 32 | 29 | ۞ ۖ ۖ |
| 7:190 | Al-A'raaf | 13 | 12 | ۚ |
| 7:193 | Al-A'raaf | 13 | 12 | ۚ |
| 7:194 | Al-A'raaf | 15 | 14 | ۖ |
| 7:195 | Al-A'raaf | 30 | 26 | ۖ ۖ ۖ ۗ |
| 7:196 | Al-A'raaf | 10 | 9 | ۖ |
| 7:198 | Al-A'raaf | 13 | 12 | ۖ |
| 7:200 | Al-A'raaf | 11 | 10 | ۚ |
| 7:203 | Al-A'raaf | 25 | 23 | ۚ ۚ |
| 7:206 | Al-A'raaf | 12 | 11 | ۩ |
| 8:1 | Al-Anfaal | 21 | 18 | ۖ ۖ ۖ |
| 8:4 | Al-Anfaal | 12 | 11 | ۚ |
| 8:10 | Al-Anfaal | 20 | 18 | ۚ ۚ |
| 8:12 | Al-Anfaal | 24 | 23 | ۚ |
| 8:13 | Al-Anfaal | 14 | 13 | ۚ |
| 8:16 | Al-Anfaal | 21 | 20 | ۖ |
| 8:17 | Al-Anfaal | 24 | 21 | ۚ ۚ ۚ |
| 8:19 | Al-Anfaal | 26 | 24 | ۖ ۖ |
| 8:22 | Al-Anfaal | 11 | 10 | ۞ |
| 8:23 | Al-Anfaal | 12 | 11 | ۖ |
| 8:24 | Al-Anfaal | 21 | 20 | ۖ |
| 8:25 | Al-Anfaal | 14 | 13 | ۖ |
| 8:29 | Al-Anfaal | 19 | 18 | ۗ |
| 8:30 | Al-Anfaal | 18 | 16 | ۚ ۖ |
| 8:31 | Al-Anfaal | 18 | 17 | ۙ |
| 8:33 | Al-Anfaal | 13 | 12 | ۚ |
| 8:34 | Al-Anfaal | 22 | 21 | ۚ |
| 8:35 | Al-Anfaal | 14 | 13 | ۚ |
| 8:36 | Al-Anfaal | 23 | 21 | ۚ ۗ |
| 8:37 | Al-Anfaal | 19 | 18 | ۚ |
| 8:39 | Al-Anfaal | 17 | 16 | ۚ |
| 8:40 | Al-Anfaal | 11 | 10 | ۚ |
| 8:41 | Al-Anfaal | 35 | 33 | ۞ ۗ |
| 8:42 | Al-Anfaal | 38 | 35 | ۚ ۙ ۗ |
| 8:43 | Al-Anfaal | 22 | 20 | ۖ ۗ |
| 8:44 | Al-Anfaal | 20 | 19 | ۗ |
| 8:46 | Al-Anfaal | 15 | 13 | ۖ ۚ |
| 8:47 | Al-Anfaal | 18 | 17 | ۚ |
| 8:48 | Al-Anfaal | 38 | 36 | ۖ ۚ |
| 8:49 | Al-Anfaal | 19 | 18 | ۗ |
| 8:50 | Al-Anfaal | 14 | 13 | ۙ |
| 8:52 | Al-Anfaal | 20 | 17 | ۙ ۚ ۗ |
| 8:53 | Al-Anfaal | 19 | 18 | ۙ |
| 8:54 | Al-Anfaal | 20 | 17 | ۙ ۚ ۚ |
| 8:58 | Al-Anfaal | 15 | 14 | ۚ |
| 8:59 | Al-Anfaal | 9 | 8 | ۚ |
| 8:60 | Al-Anfaal | 34 | 33 | ۚ |
| 8:61 | Al-Anfaal | 14 | 12 | ۞ ۚ |
| 8:62 | Al-Anfaal | 13 | 12 | ۚ |
| 8:63 | Al-Anfaal | 22 | 20 | ۚ ۚ |
| 8:65 | Al-Anfaal | 28 | 26 | ۚ ۚ |
| 8:66 | Al-Anfaal | 29 | 26 | ۚ ۚ ۗ |
| 8:67 | Al-Anfaal | 22 | 20 | ۚ ۗ |
| 8:69 | Al-Anfaal | 13 | 11 | ۚ ۚ |
| 8:70 | Al-Anfaal | 25 | 24 | ۗ |
| 8:71 | Al-Anfaal | 14 | 13 | ۗ |
| 8:72 | Al-Anfaal | 48 | 45 | ۚ ۚ ۗ |
| 8:73 | Al-Anfaal | 14 | 13 | ۚ |
| 8:74 | Al-Anfaal | 19 | 18 | ۚ |
| 8:75 | Al-Anfaal | 24 | 22 | ۚ ۗ |
| 9:2 | At-Tawba | 15 | 14 | ۙ |
| 9:3 | At-Tawba | 36 | 32 | ۙ ۚ ۖ ۗ |
| 9:4 | At-Tawba | 23 | 22 | ۚ |
| 9:5 | At-Tawba | 28 | 26 | ۚ ۚ |
| 9:6 | At-Tawba | 19 | 18 | ۚ |
| 9:7 | At-Tawba | 25 | 23 | ۖ ۚ |
| 9:8 | At-Tawba | 17 | 16 | ۚ |
| 9:9 | At-Tawba | 14 | 13 | ۚ |
| 9:10 | At-Tawba | 11 | 10 | ۚ |
| 9:11 | At-Tawba | 14 | 13 | ۗ |
| 9:12 | At-Tawba | 19 | 18 | ۙ |
| 9:13 | At-Tawba | 22 | 20 | ۚ ۚ |
| 9:15 | At-Tawba | 13 | 11 | ۗ ۗ |
| 9:16 | At-Tawba | 25 | 24 | ۚ |
| 9:17 | At-Tawba | 19 | 18 | ۚ |
| 9:18 | At-Tawba | 24 | 23 | ۖ |
| 9:19 | At-Tawba | 27 | 24 | ۞ ۚ ۗ |
| 9:20 | At-Tawba | 17 | 16 | ۚ |
| 9:22 | At-Tawba | 9 | 8 | ۚ |
| 9:23 | At-Tawba | 20 | 19 | ۚ |
| 9:24 | At-Tawba | 34 | 33 | ۗ |
| 9:25 | At-Tawba | 25 | 23 | ۙ ۙ |
| 9:26 | At-Tawba | 19 | 18 | ۚ |
| 9:27 | At-Tawba | 13 | 12 | ۗ |
| 9:28 | At-Tawba | 29 | 27 | ۚ ۚ |
| 9:30 | At-Tawba | 27 | 23 | ۖ ۖ ۚ ۚ |
| 9:31 | At-Tawba | 25 | 23 | ۖ ۚ |
| 9:34 | At-Tawba | 30 | 28 | ۞ ۗ |
| 9:35 | At-Tawba | 20 | 19 | ۖ |
| 9:36 | At-Tawba | 40 | 36 | ۚ ۚ ۚ ۚ |
| 9:37 | At-Tawba | 34 | 31 | ۖ ۚ ۗ |
| 9:38 | At-Tawba | 30 | 28 | ۚ ۚ |
| 9:39 | At-Tawba | 17 | 16 | ۗ |
| 9:40 | At-Tawba | 46 | 43 | ۖ ۗ ۗ |
| 9:41 | At-Tawba | 16 | 15 | ۚ |
| 9:42 | At-Tawba | 24 | 23 | ۚ |
| 9:44 | At-Tawba | 15 | 14 | ۗ |
| 9:46 | At-Tawba | 16 | 15 | ۞ |
| 9:47 | At-Tawba | 18 | 17 | ۗ |
| 9:49 | At-Tawba | 17 | 15 | ۚ ۗ |
| 9:50 | At-Tawba | 17 | 16 | ۖ |
| 9:51 | At-Tawba | 15 | 14 | ۚ |
| 9:52 | At-Tawba | 24 | 22 | ۖ ۖ |
| 9:53 | At-Tawba | 13 | 12 | ۖ |
| 9:55 | At-Tawba | 18 | 17 | ۚ |
| 9:60 | At-Tawba | 25 | 22 | ۞ ۖ ۗ |
| 9:61 | At-Tawba | 28 | 26 | ۚ ۚ |
| 9:63 | At-Tawba | 17 | 16 | ۚ |
| 9:64 | At-Tawba | 18 | 17 | ۚ |
| 9:65 | At-Tawba | 14 | 13 | ۚ |
| 9:66 | At-Tawba | 17 | 16 | ۚ |
| 9:67 | At-Tawba | 22 | 19 | ۚ ۚ ۗ |
| 9:68 | At-Tawba | 19 | 16 | ۚ ۚ ۖ |
| 9:69 | At-Tawba | 34 | 32 | ۚ ۖ |
| 9:70 | At-Tawba | 28 | 26 | ۚ ۖ |
| 9:71 | At-Tawba | 27 | 24 | ۚ ۚ ۗ |
| 9:72 | At-Tawba | 26 | 24 | ۚ ۚ |
| 9:73 | At-Tawba | 13 | 11 | ۚ ۖ |
| 9:74 | At-Tawba | 50 | 46 | ۚ ۚ ۖ ۚ |
| 9:75 | At-Tawba | 13 | 12 | ۞ |
| 9:79 | At-Tawba | 21 | 20 | ۙ |
| 9:80 | At-Tawba | 27 | 25 | ۚ ۗ |
| 9:81 | At-Tawba | 29 | 27 | ۗ ۚ |
| 9:83 | At-Tawba | 26 | 25 | ۖ |
| 9:84 | At-Tawba | 19 | 18 | ۖ |
| 9:85 | At-Tawba | 17 | 16 | ۚ |
| 9:88 | At-Tawba | 16 | 14 | ۚ ۖ |
| 9:89 | At-Tawba | 14 | 13 | ۚ |
| 9:90 | At-Tawba | 18 | 17 | ۚ |
| 9:91 | At-Tawba | 28 | 26 | ۚ ۚ |
| 9:93 | At-Tawba | 21 | 19 | ۞ ۚ |
| 9:94 | At-Tawba | 32 | 30 | ۚ ۚ |
| 9:95 | At-Tawba | 21 | 18 | ۖ ۖ ۖ |
| 9:96 | At-Tawba | 15 | 14 | ۖ |
| 9:97 | At-Tawba | 17 | 16 | ۗ |
| 9:98 | At-Tawba | 18 | 16 | ۚ ۗ |
| 9:99 | At-Tawba | 30 | 27 | ۚ ۚ ۗ |
| 9:100 | At-Tawba | 26 | 25 | ۚ |
| 9:101 | At-Tawba | 26 | 22 | ۖ ۖ ۖ ۚ |
| 9:102 | At-Tawba | 18 | 17 | ۚ |
| 9:103 | At-Tawba | 18 | 16 | ۖ ۗ |
| 9:105 | At-Tawba | 17 | 16 | ۖ |
| 9:106 | At-Tawba | 13 | 12 | ۗ |
| 9:107 | At-Tawba | 26 | 24 | ۚ ۖ |
| 9:108 | At-Tawba | 26 | 23 | ۚ ۚ ۚ |
| 9:109 | At-Tawba | 28 | 27 | ۗ |
| 9:110 | At-Tawba | 16 | 15 | ۗ |
| 9:111 | At-Tawba | 43 | 37 | ۞ ۚ ۖ ۚ ۚ ۚ |
| 9:112 | At-Tawba | 17 | 16 | ۗ |
| 9:114 | At-Tawba | 23 | 22 | ۚ |
| 9:115 | At-Tawba | 19 | 18 | ۚ |
| 9:116 | At-Tawba | 19 | 17 | ۖ ۚ |
| 9:117 | At-Tawba | 28 | 27 | ۚ |
| 9:118 | At-Tawba | 32 | 31 | ۚ |
| 9:120 | At-Tawba | 54 | 52 | ۚ ۚ |
| 9:122 | At-Tawba | 24 | 22 | ۞ ۚ |
| 9:123 | At-Tawba | 17 | 16 | ۚ |
| 9:124 | At-Tawba | 19 | 18 | ۚ |
| 9:127 | At-Tawba | 22 | 21 | ۚ |
| 9:129 | At-Tawba | 17 | 15 | ۖ ۖ |
| 10:1 | Yunus | 6 | 5 | ۚ |
| 10:2 | Yunus | 27 | 26 | ۗ |
| 10:3 | Yunus | 33 | 29 | ۖ ۖ ۚ ۚ |
| 10:4 | Yunus | 31 | 28 | ۖ ۚ ۚ |
| 10:5 | Yunus | 25 | 23 | ۚ ۚ |
| 10:9 | Yunus | 16 | 15 | ۖ |
| 10:10 | Yunus | 15 | 14 | ۚ |
| 10:11 | Yunus | 20 | 18 | ۞ ۖ |
| 10:12 | Yunus | 28 | 27 | ۚ |
| 10:13 | Yunus | 19 | 17 | ۙ ۚ |
| 10:15 | Yunus | 43 | 39 | ۙ ۚ ۖ ۖ |
| 10:16 | Yunus | 20 | 18 | ۖ ۚ |
| 10:17 | Yunus | 15 | 14 | ۚ |
| 10:18 | Yunus | 31 | 29 | ۚ ۚ |
| 10:19 | Yunus | 18 | 17 | ۚ |
| 10:20 | Yunus | 17 | 16 | ۖ |
| 10:21 | Yunus | 24 | 22 | ۚ ۚ |
| 10:22 | Yunus | 43 | 41 | ۖ ۙ |
| 10:23 | Yunus | 28 | 25 | ۗ ۖ ۖ |
| 10:24 | Yunus | 44 | 43 | ۚ |
| 10:26 | Yunus | 20 | 16 | ۞ ۖ ۚ ۖ |
| 10:27 | Yunus | 31 | 27 | ۖ ۖ ۚ ۖ |
| 10:28 | Yunus | 20 | 18 | ۚ ۖ |
| 10:30 | Yunus | 18 | 16 | ۚ ۖ |
| 10:31 | Yunus | 29 | 27 | ۚ ۚ |
| 10:32 | Yunus | 13 | 11 | ۖ ۖ |
| 10:34 | Yunus | 19 | 17 | ۚ ۖ |
| 10:35 | Yunus | 32 | 29 | ۚ ۗ ۖ |
| 10:36 | Yunus | 19 | 17 | ۚ ۚ |
| 10:38 | Yunus | 17 | 16 | ۖ |
| 10:39 | Yunus | 21 | 19 | ۚ ۖ |
| 10:40 | Yunus | 13 | 12 | ۚ |
| 10:41 | Yunus | 16 | 15 | ۖ |
| 10:42 | Yunus | 12 | 11 | ۚ |
| 10:43 | Yunus | 12 | 11 | ۚ |
| 10:45 | Yunus | 21 | 20 | ۚ |
| 10:47 | Yunus | 13 | 12 | ۖ |
| 10:49 | Yunus | 25 | 22 | ۗ ۚ ۖ |
| 10:51 | Yunus | 12 | 11 | ۚ |
| 10:53 | Yunus | 14 | 11 | ۞ ۖ ۖ |
| 10:54 | Yunus | 24 | 21 | ۗ ۖ ۚ |
| 10:55 | Yunus | 17 | 16 | ۗ |
| 10:59 | Yunus | 21 | 20 | ۖ |
| 10:60 | Yunus | 20 | 19 | ۗ |
| 10:61 | Yunus | 43 | 42 | ۚ |
| 10:64 | Yunus | 17 | 15 | ۚ ۚ |
| 10:65 | Yunus | 12 | 10 | ۘ ۚ |
| 10:66 | Yunus | 27 | 25 | ۗ ۚ |
| 10:67 | Yunus | 16 | 15 | ۚ |
| 10:68 | Yunus | 30 | 25 | ۗ ۖ ۖ ۚ ۚ |
| 10:71 | Yunus | 34 | 33 | ۞ |
| 10:72 | Yunus | 18 | 16 | ۖ ۖ |
| 10:73 | Yunus | 18 | 17 | ۖ |
| 10:74 | Yunus | 23 | 22 | ۚ |
| 10:77 | Yunus | 12 | 11 | ۖ |
| 10:81 | Yunus | 19 | 17 | ۖ ۖ |
| 10:83 | Yunus | 23 | 22 | ۚ |
| 10:87 | Yunus | 17 | 16 | ۗ |
| 10:88 | Yunus | 30 | 29 | ۖ |
| 10:90 | Yunus | 29 | 27 | ۞ ۖ |
| 10:92 | Yunus | 15 | 14 | ۚ |
| 10:93 | Yunus | 25 | 24 | ۚ |
| 10:94 | Yunus | 23 | 22 | ۚ |
| 10:99 | Yunus | 16 | 15 | ۚ |
| 10:100 | Yunus | 15 | 14 | ۚ |
| 10:101 | Yunus | 15 | 14 | ۚ |
| 10:102 | Yunus | 16 | 15 | ۚ |
| 10:103 | Yunus | 11 | 10 | ۚ |
| 10:104 | Yunus | 27 | 26 | ۖ |
| 10:106 | Yunus | 17 | 16 | ۖ |
| 10:107 | Yunus | 27 | 24 | ۖ ۚ ۚ |
| 10:108 | Yunus | 25 | 22 | ۖ ۖ ۖ |
| 10:109 | Yunus | 12 | 11 | ۚ |
| 11:1 | Hud | 11 | 10 | ۚ |
| 11:2 | Hud | 10 | 9 | ۚ |
| 11:3 | Hud | 26 | 25 | ۖ |
| 11:4 | Hud | 9 | 8 | ۖ |
| 11:5 | Hud | 21 | 19 | ۚ ۚ |
| 11:6 | Hud | 18 | 16 | ۞ ۚ |
| 11:7 | Hud | 32 | 31 | ۗ |
| 11:8 | Hud | 23 | 22 | ۗ |
| 11:10 | Hud | 14 | 13 | ۚ |
| 11:12 | Hud | 29 | 27 | ۚ ۚ |
| 11:13 | Hud | 19 | 18 | ۖ |
| 11:14 | Hud | 17 | 16 | ۖ |
| 11:16 | Hud | 17 | 16 | ۖ |
| 11:17 | Hud | 43 | 39 | ۚ ۚ ۚ ۚ |
| 11:18 | Hud | 25 | 23 | ۚ ۚ |
| 11:20 | Hud | 26 | 24 | ۘ ۚ |
| 11:23 | Hud | 15 | 14 | ۖ |
| 11:24 | Hud | 14 | 11 | ۞ ۚ ۚ |
| 11:26 | Hud | 12 | 11 | ۖ |
| 11:29 | Hud | 25 | 22 | ۖ ۚ ۚ |
| 11:30 | Hud | 10 | 9 | ۚ |
| 11:31 | Hud | 33 | 31 | ۖ ۖ |
| 11:34 | Hud | 19 | 18 | ۚ |
| 11:35 | Hud | 13 | 12 | ۖ |
| 11:37 | Hud | 12 | 11 | ۚ |
| 11:38 | Hud | 20 | 19 | ۚ |
| 11:40 | Hud | 27 | 26 | ۚ |
| 11:41 | Hud | 13 | 11 | ۞ ۚ |
| 11:43 | Hud | 25 | 23 | ۚ ۚ |
| 11:44 | Hud | 18 | 17 | ۖ |
| 11:46 | Hud | 26 | 23 | ۖ ۖ ۖ |
| 11:47 | Hud | 20 | 19 | ۖ |
| 11:48 | Hud | 19 | 18 | ۚ |
| 11:49 | Hud | 22 | 19 | ۖ ۖ ۖ |
| 11:50 | Hud | 19 | 17 | ۚ ۖ |
| 11:51 | Hud | 15 | 13 | ۖ ۚ |
| 11:54 | Hud | 17 | 16 | ۗ |
| 11:55 | Hud | 8 | 7 | ۖ |
| 11:56 | Hud | 20 | 18 | ۚ ۚ |
| 11:57 | Hud | 23 | 21 | ۚ ۚ |
| 11:59 | Hud | 13 | 12 | ۖ |
| 11:60 | Hud | 19 | 17 | ۗ ۗ |
| 11:61 | Hud | 31 | 27 | ۞ ۚ ۖ ۚ |
| 11:62 | Hud | 22 | 21 | ۖ |
| 11:63 | Hud | 23 | 22 | ۖ |
| 11:65 | Hud | 12 | 11 | ۖ |
| 11:66 | Hud | 19 | 18 | ۗ |
| 11:68 | Hud | 14 | 12 | ۗ ۗ |
| 11:69 | Hud | 17 | 15 | ۖ ۖ |
| 11:70 | Hud | 19 | 18 | ۚ |
| 11:72 | Hud | 13 | 12 | ۖ |
| 11:73 | Hud | 16 | 14 | ۖ ۚ |
| 11:76 | Hud | 16 | 14 | ۖ ۖ |
| 11:78 | Hud | 29 | 26 | ۚ ۖ ۖ |
| 11:81 | Hud | 33 | 29 | ۖ ۖ ۚ ۚ |
| 11:83 | Hud | 9 | 8 | ۖ |
| 11:84 | Hud | 30 | 26 | ۞ ۚ ۖ ۚ |
| 11:85 | Hud | 15 | 14 | ۖ |
| 11:86 | Hud | 12 | 11 | ۚ |
| 11:87 | Hud | 21 | 20 | ۖ |
| 11:88 | Hud | 39 | 35 | ۚ ۚ ۚ ۚ |
| 11:89 | Hud | 23 | 22 | ۚ |
| 11:90 | Hud | 10 | 9 | ۚ |
| 11:91 | Hud | 20 | 18 | ۖ ۖ |
| 11:92 | Hud | 16 | 15 | ۖ |
| 11:93 | Hud | 21 | 19 | ۖ ۖ |
| 11:95 | Hud | 11 | 10 | ۗ |
| 11:97 | Hud | 11 | 10 | ۖ |
| 11:98 | Hud | 10 | 9 | ۖ |
| 11:99 | Hud | 10 | 9 | ۚ |
| 11:100 | Hud | 10 | 9 | ۖ |
| 11:101 | Hud | 26 | 24 | ۖ ۖ |
| 11:102 | Hud | 13 | 12 | ۚ |
| 11:103 | Hud | 17 | 16 | ۚ |
| 11:105 | Hud | 11 | 10 | ۚ |
| 11:107 | Hud | 16 | 15 | ۚ |
| 11:108 | Hud | 20 | 18 | ۞ ۖ |
| 11:109 | Hud | 22 | 20 | ۚ ۚ |
| 11:110 | Hud | 20 | 18 | ۚ ۚ |
| 11:111 | Hud | 11 | 10 | ۚ |
| 11:112 | Hud | 13 | 12 | ۚ |
| 11:114 | Hud | 16 | 14 | ۚ ۚ |
| 11:116 | Hud | 27 | 26 | ۗ |
| 11:118 | Hud | 11 | 10 | ۖ |
| 11:119 | Hud | 17 | 15 | ۚ ۗ |
| 11:120 | Hud | 18 | 17 | ۚ |
| 11:123 | Hud | 17 | 16 | ۚ |
| 12:1 | Yusuf | 6 | 5 | ۚ |
| 12:5 | Yusuf | 16 | 15 | ۖ |
| 12:6 | Yusuf | 26 | 25 | ۚ |
| 12:7 | Yusuf | 8 | 7 | ۞ |
| 12:15 | Yusuf | 18 | 17 | ۚ |
| 12:17 | Yusuf | 19 | 18 | ۖ |
| 12:18 | Yusuf | 21 | 18 | ۚ ۖ ۖ |
| 12:19 | Yusuf | 19 | 16 | ۖ ۚ ۚ |
| 12:21 | Yusuf | 34 | 32 | ۚ ۚ |
| 12:22 | Yusuf | 10 | 9 | ۚ |
| 12:23 | Yusuf | 26 | 23 | ۚ ۖ ۖ |
| 12:24 | Yusuf | 22 | 19 | ۖ ۚ ۚ |
| 12:25 | Yusuf | 24 | 23 | ۚ |
| 12:26 | Yusuf | 20 | 19 | ۚ |
| 12:28 | Yusuf | 14 | 13 | ۖ |
| 12:29 | Yusuf | 12 | 10 | ۚ ۖ |
| 12:30 | Yusuf | 21 | 18 | ۞ ۖ ۖ |
| 12:31 | Yusuf | 33 | 32 | ۖ |
| 12:32 | Yusuf | 21 | 19 | ۖ ۖ |
| 12:33 | Yusuf | 18 | 17 | ۖ |
| 12:34 | Yusuf | 11 | 10 | ۚ |
| 12:36 | Yusuf | 31 | 27 | ۖ ۖ ۖ ۖ |
| 12:37 | Yusuf | 28 | 26 | ۚ ۚ |
| 12:38 | Yusuf | 28 | 26 | ۚ ۚ |
| 12:40 | Yusuf | 35 | 32 | ۚ ۚ ۚ |
| 12:41 | Yusuf | 21 | 19 | ۖ ۚ |
| 12:43 | Yusuf | 25 | 24 | ۖ |
| 12:44 | Yusuf | 9 | 8 | ۖ |
| 12:50 | Yusuf | 24 | 22 | ۖ ۚ |
| 12:51 | Yusuf | 31 | 29 | ۚ ۚ |
| 12:53 | Yusuf | 18 | 15 | ۞ ۚ ۚ |
| 12:54 | Yusuf | 15 | 14 | ۖ |
| 12:55 | Yusuf | 9 | 8 | ۖ |
| 12:56 | Yusuf | 19 | 17 | ۚ ۖ |
| 12:59 | Yusuf | 18 | 17 | ۚ |
| 12:64 | Yusuf | 19 | 17 | ۖ ۖ |
| 12:65 | Yusuf | 29 | 25 | ۖ ۖ ۖ ۖ |
| 12:66 | Yusuf | 25 | 24 | ۖ |
| 12:67 | Yusuf | 31 | 27 | ۖ ۖ ۖ ۖ |
| 12:68 | Yusuf | 31 | 30 | ۚ |
| 12:69 | Yusuf | 17 | 16 | ۖ |
| 12:75 | Yusuf | 12 | 11 | ۚ |
| 12:76 | Yusuf | 37 | 33 | ۚ ۖ ۚ ۗ |
| 12:77 | Yusuf | 28 | 24 | ۞ ۚ ۚ ۖ |
| 12:78 | Yusuf | 16 | 15 | ۖ |
| 12:80 | Yusuf | 40 | 37 | ۖ ۖ ۖ |
| 12:82 | Yusuf | 12 | 11 | ۖ |
| 12:83 | Yusuf | 21 | 18 | ۖ ۖ ۚ |
| 12:87 | Yusuf | 21 | 20 | ۖ |
| 12:88 | Yusuf | 22 | 21 | ۖ |
| 12:90 | Yusuf | 26 | 23 | ۖ ۖ ۖ |
| 12:92 | Yusuf | 13 | 11 | ۖ ۖ |
| 12:94 | Yusuf | 13 | 12 | ۖ |
| 12:96 | Yusuf | 21 | 20 | ۖ |
| 12:98 | Yusuf | 10 | 9 | ۖ |
| 12:100 | Yusuf | 50 | 46 | ۖ ۖ ۚ ۚ |
| 12:101 | Yusuf | 24 | 21 | ۞ ۚ ۖ |
| 12:102 | Yusuf | 15 | 14 | ۖ |
| 12:104 | Yusuf | 11 | 10 | ۚ |
| 12:108 | Yusuf | 19 | 17 | ۚ ۖ |
| 12:109 | Yusuf | 32 | 29 | ۗ ۗ ۗ |
| 12:110 | Yusuf | 20 | 19 | ۖ |
| 12:111 | Yusuf | 24 | 23 | ۗ |
| 13:1 | Ar-Ra'd | 17 | 15 | ۚ ۗ |
| 13:2 | Ar-Ra'd | 30 | 26 | ۖ ۖ ۖ ۚ |
| 13:3 | Ar-Ra'd | 27 | 24 | ۖ ۖ ۚ |
| 13:4 | Ar-Ra'd | 28 | 27 | ۚ |
| 13:5 | Ar-Ra'd | 30 | 25 | ۞ ۗ ۖ ۖ ۖ |
| 13:6 | Ar-Ra'd | 22 | 20 | ۗ ۖ |
| 13:7 | Ar-Ra'd | 17 | 15 | ۗ ۖ |
| 13:8 | Ar-Ra'd | 16 | 15 | ۖ |
| 13:11 | Ar-Ra'd | 38 | 35 | ۗ ۗ ۚ |
| 13:14 | Ar-Ra'd | 29 | 27 | ۖ ۚ |
| 13:15 | Ar-Ra'd | 12 | 11 | ۩ |
| 13:16 | Ar-Ra'd | 49 | 45 | ۚ ۚ ۗ ۚ |
| 13:17 | Ar-Ra'd | 47 | 42 | ۚ ۚ ۚ ۖ ۚ |
| 13:18 | Ar-Ra'd | 30 | 27 | ۚ ۚ ۖ |
| 13:19 | Ar-Ra'd | 17 | 15 | ۞ ۚ |
| 13:23 | Ar-Ra'd | 16 | 15 | ۖ |
| 13:24 | Ar-Ra'd | 8 | 7 | ۚ |
| 13:25 | Ar-Ra'd | 24 | 23 | ۙ |
| 13:26 | Ar-Ra'd | 17 | 16 | ۚ |
| 13:27 | Ar-Ra'd | 20 | 19 | ۗ |
| 13:28 | Ar-Ra'd | 12 | 11 | ۗ |
| 13:30 | Ar-Ra'd | 29 | 28 | ۚ |
| 13:31 | Ar-Ra'd | 55 | 51 | ۗ ۗ ۗ ۚ |
| 13:32 | Ar-Ra'd | 14 | 13 | ۖ |
| 13:33 | Ar-Ra'd | 43 | 39 | ۗ ۚ ۗ ۗ |
| 13:34 | Ar-Ra'd | 16 | 14 | ۖ ۖ |
| 13:35 | Ar-Ra'd | 24 | 19 | ۞ ۖ ۖ ۚ ۖ |
| 13:36 | Ar-Ra'd | 28 | 25 | ۖ ۚ ۚ |
| 13:37 | Ar-Ra'd | 20 | 19 | ۚ |
| 13:38 | Ar-Ra'd | 23 | 21 | ۚ ۗ |
| 13:39 | Ar-Ra'd | 9 | 8 | ۖ |
| 13:41 | Ar-Ra'd | 18 | 16 | ۚ ۚ |
| 13:42 | Ar-Ra'd | 20 | 18 | ۖ ۗ |
| 13:43 | Ar-Ra'd | 16 | 15 | ۚ |
| 14:1 | Ibrahim | 17 | 16 | ۚ |
| 14:2 | Ibrahim | 15 | 14 | ۗ |
| 14:3 | Ibrahim | 17 | 16 | ۚ |
| 14:4 | Ibrahim | 21 | 19 | ۖ ۚ |
| 14:5 | Ibrahim | 22 | 21 | ۚ |
| 14:6 | Ibrahim | 27 | 26 | ۚ |
| 14:7 | Ibrahim | 12 | 11 | ۖ |
| 14:9 | Ibrahim | 40 | 37 | ۛ ۛ ۚ |
| 14:10 | Ibrahim | 36 | 33 | ۞ ۖ ۚ |
| 14:11 | Ibrahim | 31 | 29 | ۖ ۚ |
| 14:12 | Ibrahim | 19 | 17 | ۚ ۚ |
| 14:13 | Ibrahim | 17 | 16 | ۖ |
| 14:14 | Ibrahim | 11 | 10 | ۚ |
| 14:17 | Ibrahim | 17 | 16 | ۖ |
| 14:18 | Ibrahim | 25 | 22 | ۖ ۖ ۚ |
| 14:19 | Ibrahim | 15 | 14 | ۚ |
| 14:21 | Ibrahim | 36 | 34 | ۚ ۖ |
| 14:22 | Ibrahim | 49 | 44 | ۖ ۖ ۖ ۖ ۗ |
| 14:23 | Ibrahim | 18 | 17 | ۖ |
| 14:25 | Ibrahim | 13 | 12 | ۗ |
| 14:27 | Ibrahim | 20 | 18 | ۖ ۚ |
| 14:28 | Ibrahim | 13 | 12 | ۞ |
| 14:29 | Ibrahim | 5 | 4 | ۖ |
| 14:30 | Ibrahim | 13 | 12 | ۗ |
| 14:32 | Ibrahim | 27 | 25 | ۖ ۖ |
| 14:33 | Ibrahim | 10 | 9 | ۖ |
| 14:34 | Ibrahim | 17 | 15 | ۚ ۗ |
| 14:36 | Ibrahim | 17 | 15 | ۖ ۖ |
| 14:38 | Ibrahim | 19 | 18 | ۗ |
| 14:39 | Ibrahim | 14 | 13 | ۚ |
| 14:40 | Ibrahim | 10 | 9 | ۚ |
| 14:42 | Ibrahim | 14 | 13 | ۚ |
| 14:43 | Ibrahim | 10 | 9 | ۖ |
| 14:44 | Ibrahim | 27 | 26 | ۗ |
| 14:47 | Ibrahim | 12 | 11 | ۗ |
| 14:48 | Ibrahim | 11 | 10 | ۖ |
| 14:51 | Ibrahim | 11 | 10 | ۚ |
| 15:1 | Al-Hijr | 7 | 6 | ۚ |
| 15:3 | Al-Hijr | 8 | 7 | ۖ |
| 15:13 | Al-Hijr | 8 | 7 | ۖ |
| 15:25 | Al-Hijr | 8 | 7 | ۚ |
| 15:49 | Al-Hijr | 7 | 6 | ۞ |
| 15:60 | Al-Hijr | 7 | 6 | ۙ |
| 15:85 | Al-Hijr | 16 | 14 | ۗ ۖ |
| 15:96 | Al-Hijr | 9 | 8 | ۚ |
| 16:1 | An-Nahl | 10 | 9 | ۚ |
| 16:3 | An-Nahl | 8 | 7 | ۚ |
| 16:5 | An-Nahl | 9 | 8 | ۗ |
| 16:7 | An-Nahl | 15 | 14 | ۚ |
| 16:8 | An-Nahl | 10 | 9 | ۚ |
| 16:9 | An-Nahl | 11 | 10 | ۚ |
| 16:10 | An-Nahl | 14 | 13 | ۖ |
| 16:11 | An-Nahl | 17 | 16 | ۗ |
| 16:12 | An-Nahl | 17 | 15 | ۖ ۗ |
| 16:13 | An-Nahl | 14 | 13 | ۗ |
| 16:16 | An-Nahl | 5 | 4 | ۚ |
| 16:17 | An-Nahl | 8 | 7 | ۗ |
| 16:18 | An-Nahl | 11 | 10 | ۗ |
| 16:21 | An-Nahl | 8 | 7 | ۖ |
| 16:22 | An-Nahl | 12 | 11 | ۚ |
| 16:23 | An-Nahl | 14 | 13 | ۚ |
| 16:24 | An-Nahl | 10 | 9 | ۙ |
| 16:25 | An-Nahl | 17 | 15 | ۙ ۗ |
| 16:27 | An-Nahl | 22 | 21 | ۚ |
| 16:28 | An-Nahl | 21 | 19 | ۖ ۚ |
| 16:29 | An-Nahl | 9 | 8 | ۖ |
| 16:30 | An-Nahl | 25 | 20 | ۞ ۚ ۗ ۚ ۚ |
| 16:31 | An-Nahl | 17 | 15 | ۖ ۚ |
| 16:32 | An-Nahl | 13 | 12 | ۙ |
| 16:33 | An-Nahl | 24 | 22 | ۚ ۚ |
| 16:35 | An-Nahl | 34 | 32 | ۚ ۚ |
| 16:36 | An-Nahl | 30 | 28 | ۖ ۚ |
| 16:37 | An-Nahl | 15 | 14 | ۖ |
| 16:38 | An-Nahl | 20 | 18 | ۙ ۚ |
| 16:41 | An-Nahl | 20 | 18 | ۖ ۚ |
| 16:43 | An-Nahl | 16 | 15 | ۚ |
| 16:44 | An-Nahl | 13 | 12 | ۗ |
| 16:50 | An-Nahl | 8 | 7 | ۩ |
| 16:51 | An-Nahl | 15 | 12 | ۞ ۖ ۖ |
| 16:52 | An-Nahl | 12 | 11 | ۚ |
| 16:53 | An-Nahl | 13 | 12 | ۖ |
| 16:55 | An-Nahl | 8 | 6 | ۚ ۖ |
| 16:56 | An-Nahl | 13 | 12 | ۗ |
| 16:57 | An-Nahl | 8 | 7 | ۙ |
| 16:59 | An-Nahl | 21 | 19 | ۚ ۗ |
| 16:60 | An-Nahl | 14 | 12 | ۖ ۚ |
| 16:61 | An-Nahl | 25 | 23 | ۖ ۖ |
| 16:62 | An-Nahl | 18 | 17 | ۖ |
| 16:64 | An-Nahl | 15 | 14 | ۙ |
| 16:65 | An-Nahl | 17 | 16 | ۚ |
| 16:66 | An-Nahl | 18 | 17 | ۖ |
| 16:67 | An-Nahl | 16 | 15 | ۗ |
| 16:69 | An-Nahl | 26 | 24 | ۚ ۗ |
| 16:70 | An-Nahl | 22 | 20 | ۚ ۚ |
| 16:71 | An-Nahl | 24 | 22 | ۚ ۚ |
| 16:72 | An-Nahl | 22 | 21 | ۚ |
| 16:74 | An-Nahl | 11 | 10 | ۚ |
| 16:75 | An-Nahl | 31 | 27 | ۞ ۖ ۚ ۚ |
| 16:76 | An-Nahl | 31 | 29 | ۖ ۙ |
| 16:77 | An-Nahl | 21 | 19 | ۚ ۚ |
| 16:78 | An-Nahl | 16 | 15 | ۙ |
| 16:79 | An-Nahl | 19 | 18 | ۗ |
| 16:80 | An-Nahl | 26 | 25 | ۙ |
| 16:81 | An-Nahl | 26 | 25 | ۚ |
| 16:86 | An-Nahl | 20 | 19 | ۖ |
| 16:87 | An-Nahl | 11 | 10 | ۖ |
| 16:89 | An-Nahl | 26 | 24 | ۖ ۚ |
| 16:90 | An-Nahl | 18 | 16 | ۞ ۚ |
| 16:91 | An-Nahl | 21 | 20 | ۚ |
| 16:92 | An-Nahl | 34 | 32 | ۚ ۚ |
| 16:93 | An-Nahl | 18 | 17 | ۚ |
| 16:94 | An-Nahl | 20 | 19 | ۖ |
| 16:95 | An-Nahl | 16 | 15 | ۚ |
| 16:96 | An-Nahl | 17 | 15 | ۖ ۗ |
| 16:97 | An-Nahl | 19 | 18 | ۖ |
| 16:101 | An-Nahl | 19 | 17 | ۙ ۚ |
| 16:103 | An-Nahl | 17 | 16 | ۗ |
| 16:105 | An-Nahl | 12 | 11 | ۖ |
| 16:108 | An-Nahl | 12 | 11 | ۖ |
| 16:111 | An-Nahl | 16 | 15 | ۞ |
| 16:115 | An-Nahl | 23 | 22 | ۖ |
| 16:116 | An-Nahl | 23 | 22 | ۚ |
| 16:118 | An-Nahl | 16 | 15 | ۖ |
| 16:121 | An-Nahl | 8 | 7 | ۚ |
| 16:122 | An-Nahl | 10 | 9 | ۖ |
| 16:123 | An-Nahl | 13 | 12 | ۖ |
| 16:124 | An-Nahl | 18 | 17 | ۚ |
| 16:125 | An-Nahl | 25 | 22 | ۖ ۚ ۖ |
| 16:126 | An-Nahl | 13 | 12 | ۖ |
| 16:127 | An-Nahl | 15 | 14 | ۚ |
| 17:1 | Al-Israa | 22 | 21 | ۚ |
| 17:3 | Al-Israa | 10 | 9 | ۚ |
| 17:5 | Al-Israa | 18 | 17 | ۚ |
| 17:7 | Al-Israa | 25 | 23 | ۖ ۚ |
| 17:8 | Al-Israa | 13 | 11 | ۚ ۘ |
| 17:11 | Al-Israa | 9 | 8 | ۖ |
| 17:12 | Al-Israa | 25 | 23 | ۖ ۚ |
| 17:13 | Al-Israa | 14 | 13 | ۖ |
| 17:15 | Al-Israa | 24 | 21 | ۖ ۚ ۗ |
| 17:17 | Al-Israa | 14 | 13 | ۗ |
| 17:20 | Al-Israa | 13 | 12 | ۚ |
| 17:21 | Al-Israa | 12 | 11 | ۚ |
| 17:23 | Al-Israa | 27 | 25 | ۞ ۚ |
| 17:25 | Al-Israa | 13 | 12 | ۚ |
| 17:27 | Al-Israa | 10 | 9 | ۖ |
| 17:30 | Al-Israa | 13 | 12 | ۚ |
| 17:31 | Al-Israa | 15 | 13 | ۖ ۚ |
| 17:32 | Al-Israa | 9 | 8 | ۖ |
| 17:33 | Al-Israa | 24 | 22 | ۗ ۖ |
| 17:34 | Al-Israa | 19 | 17 | ۚ ۖ |
| 17:35 | Al-Israa | 12 | 11 | ۚ |
| 17:36 | Al-Israa | 17 | 16 | ۚ |
| 17:37 | Al-Israa | 14 | 13 | ۖ |
| 17:39 | Al-Israa | 19 | 18 | ۗ |
| 17:40 | Al-Israa | 12 | 11 | ۚ |
| 17:44 | Al-Israa | 23 | 21 | ۚ ۗ |
| 17:46 | Al-Israa | 20 | 19 | ۚ |
| 17:50 | Al-Israa | 6 | 5 | ۞ |
| 17:51 | Al-Israa | 29 | 25 | ۚ ۖ ۚ ۖ |
| 17:53 | Al-Israa | 18 | 16 | ۚ ۚ |
| 17:54 | Al-Israa | 16 | 14 | ۖ ۚ |
| 17:55 | Al-Israa | 17 | 15 | ۗ ۖ |
| 17:57 | Al-Israa | 19 | 18 | ۚ |
| 17:58 | Al-Israa | 19 | 18 | ۚ |
| 17:59 | Al-Israa | 23 | 21 | ۚ ۚ |
| 17:60 | Al-Israa | 27 | 25 | ۚ ۚ |
| 17:64 | Al-Israa | 20 | 19 | ۚ |
| 17:65 | Al-Israa | 10 | 9 | ۚ |
| 17:66 | Al-Israa | 15 | 14 | ۚ |
| 17:67 | Al-Israa | 20 | 18 | ۖ ۚ |
| 17:69 | Al-Israa | 23 | 22 | ۙ |
| 17:70 | Al-Israa | 18 | 17 | ۞ |
| 17:71 | Al-Israa | 16 | 15 | ۖ |
| 17:73 | Al-Israa | 14 | 13 | ۖ |
| 17:76 | Al-Israa | 14 | 13 | ۖ |
| 17:77 | Al-Israa | 12 | 11 | ۖ |
| 17:78 | Al-Israa | 15 | 14 | ۖ |
| 17:81 | Al-Israa | 10 | 9 | ۚ |
| 17:82 | Al-Israa | 14 | 13 | ۙ |
| 17:83 | Al-Israa | 13 | 12 | ۖ |
| 17:85 | Al-Israa | 15 | 14 | ۖ |
| 17:87 | Al-Israa | 10 | 9 | ۚ |
| 17:93 | Al-Israa | 27 | 26 | ۗ |
| 17:96 | Al-Israa | 12 | 11 | ۚ |
| 17:97 | Al-Israa | 31 | 27 | ۖ ۖ ۖ ۖ |
| 17:99 | Al-Israa | 24 | 23 | ۞ |
| 17:100 | Al-Israa | 15 | 14 | ۚ |
| 17:101 | Al-Israa | 19 | 18 | ۖ |
| 17:105 | Al-Israa | 10 | 9 | ۗ |
| 17:107 | Al-Israa | 19 | 18 | ۚ |
| 17:109 | Al-Israa | 6 | 5 | ۩ |
| 17:110 | Al-Israa | 24 | 22 | ۖ ۚ |
| 17:111 | Al-Israa | 22 | 21 | ۖ |
| 18:1 | Al-Kahf | 12 | 11 | ۜ |
| 18:5 | Al-Kahf | 18 | 16 | ۚ ۚ |
| 18:13 | Al-Kahf | 12 | 11 | ۚ |
| 18:14 | Al-Kahf | 20 | 19 | ۖ |
| 18:15 | Al-Kahf | 20 | 18 | ۖ ۖ |
| 18:17 | Al-Kahf | 38 | 34 | ۞ ۚ ۗ ۖ |
| 18:18 | Al-Kahf | 25 | 22 | ۚ ۖ ۚ |
| 18:19 | Al-Kahf | 41 | 38 | ۚ ۖ ۚ |
| 18:21 | Al-Kahf | 35 | 32 | ۖ ۖ ۚ |
| 18:22 | Al-Kahf | 36 | 33 | ۖ ۚ ۗ |
| 18:24 | Al-Kahf | 18 | 17 | ۚ |
| 18:26 | Al-Kahf | 26 | 23 | ۖ ۖ ۚ |
| 18:27 | Al-Kahf | 16 | 15 | ۖ |
| 18:28 | Al-Kahf | 32 | 30 | ۖ ۖ |
| 18:29 | Al-Kahf | 32 | 28 | ۖ ۚ ۚ ۚ |
| 18:31 | Al-Kahf | 29 | 28 | ۚ |
| 18:32 | Al-Kahf | 15 | 14 | ۞ |
| 18:33 | Al-Kahf | 12 | 11 | ۚ |
| 18:39 | Al-Kahf | 20 | 19 | ۚ |
| 18:44 | Al-Kahf | 10 | 9 | ۚ |
| 18:45 | Al-Kahf | 24 | 23 | ۗ |
| 18:46 | Al-Kahf | 14 | 13 | ۖ |
| 18:48 | Al-Kahf | 17 | 16 | ۚ |
| 18:49 | Al-Kahf | 29 | 27 | ۚ ۗ |
| 18:50 | Al-Kahf | 28 | 26 | ۗ ۚ |
| 18:51 | Al-Kahf | 14 | 13 | ۞ |
| 18:54 | Al-Kahf | 15 | 14 | ۚ |
| 18:56 | Al-Kahf | 20 | 18 | ۚ ۖ |
| 18:57 | Al-Kahf | 32 | 30 | ۚ ۖ |
| 18:58 | Al-Kahf | 21 | 19 | ۖ ۚ |
| 18:63 | Al-Kahf | 21 | 20 | ۚ |
| 18:64 | Al-Kahf | 10 | 9 | ۚ |
| 18:71 | Al-Kahf | 16 | 15 | ۖ |
| 18:75 | Al-Kahf | 10 | 9 | ۞ |
| 18:76 | Al-Kahf | 14 | 13 | ۖ |
| 18:77 | Al-Kahf | 25 | 24 | ۖ |
| 18:78 | Al-Kahf | 13 | 12 | ۚ |
| 18:82 | Al-Kahf | 37 | 35 | ۚ ۚ |
| 18:83 | Al-Kahf | 10 | 9 | ۖ |
| 18:86 | Al-Kahf | 25 | 24 | ۗ |
| 18:88 | Al-Kahf | 14 | 13 | ۖ |
| 18:96 | Al-Kahf | 21 | 19 | ۖ ۖ |
| 18:98 | Al-Kahf | 17 | 15 | ۖ ۖ |
| 18:99 | Al-Kahf | 13 | 11 | ۞ ۖ |
| 18:102 | Al-Kahf | 15 | 14 | ۚ |
| 18:110 | Al-Kahf | 25 | 24 | ۖ |
| 19:6 | Maryam | 9 | 8 | ۖ |
| 19:10 | Maryam | 14 | 13 | ۚ |
| 19:12 | Maryam | 8 | 7 | ۖ |
| 19:13 | Maryam | 7 | 6 | ۖ |
| 19:21 | Maryam | 17 | 15 | ۖ ۚ |
| 19:22 | Maryam | 6 | 5 | ۞ |
| 19:26 | Maryam | 19 | 18 | ۖ |
| 19:27 | Maryam | 11 | 10 | ۖ |
| 19:29 | Maryam | 11 | 10 | ۖ |
| 19:34 | Maryam | 10 | 9 | ۚ |
| 19:35 | Maryam | 18 | 16 | ۖ ۚ |
| 19:36 | Maryam | 9 | 8 | ۚ |
| 19:37 | Maryam | 12 | 11 | ۖ |
| 19:38 | Maryam | 12 | 11 | ۖ |
| 19:41 | Maryam | 9 | 8 | ۚ |
| 19:44 | Maryam | 10 | 9 | ۖ |
| 19:46 | Maryam | 14 | 12 | ۖ ۖ |
| 19:47 | Maryam | 12 | 10 | ۖ ۖ |
| 19:49 | Maryam | 15 | 14 | ۖ |
| 19:51 | Maryam | 11 | 10 | ۚ |
| 19:54 | Maryam | 12 | 11 | ۚ |
| 19:56 | Maryam | 9 | 8 | ۚ |
| 19:58 | Maryam | 31 | 29 | ۚ ۩ |
| 19:59 | Maryam | 13 | 11 | ۞ ۖ |
| 19:61 | Maryam | 12 | 11 | ۚ |
| 19:62 | Maryam | 12 | 11 | ۖ |
| 19:64 | Maryam | 20 | 18 | ۖ ۚ |
| 19:65 | Maryam | 13 | 12 | ۚ |
| 19:71 | Maryam | 10 | 9 | ۚ |
| 19:75 | Maryam | 26 | 25 | ۚ |
| 19:76 | Maryam | 14 | 13 | ۗ |
| 19:79 | Maryam | 10 | 9 | ۚ |
| 19:82 | Maryam | 7 | 6 | ۚ |
| 19:84 | Maryam | 8 | 7 | ۖ |
| 20:8 | Taa-Haa | 9 | 8 | ۖ |
| 20:12 | Taa-Haa | 10 | 9 | ۖ |
| 20:21 | Taa-Haa | 8 | 7 | ۖ |
| 20:39 | Taa-Haa | 23 | 22 | ۚ |
| 20:40 | Taa-Haa | 37 | 34 | ۖ ۚ ۚ |
| 20:46 | Taa-Haa | 8 | 7 | ۖ |
| 20:47 | Taa-Haa | 23 | 21 | ۖ ۖ |
| 20:52 | Taa-Haa | 12 | 11 | ۖ |
| 20:54 | Taa-Haa | 10 | 9 | ۗ |
| 20:55 | Taa-Haa | 9 | 8 | ۞ |
| 20:61 | Taa-Haa | 16 | 15 | ۖ |
| 20:64 | Taa-Haa | 11 | 10 | ۚ |
| 20:66 | Taa-Haa | 13 | 12 | ۖ |
| 20:69 | Taa-Haa | 18 | 16 | ۖ ۖ |
| 20:71 | Taa-Haa | 28 | 26 | ۖ ۖ |
| 20:72 | Taa-Haa | 21 | 19 | ۖ ۖ |
| 20:73 | Taa-Haa | 15 | 14 | ۗ |
| 20:76 | Taa-Haa | 13 | 12 | ۚ |
| 20:81 | Taa-Haa | 18 | 17 | ۖ |
| 20:83 | Taa-Haa | 6 | 5 | ۞ |
| 20:86 | Taa-Haa | 28 | 26 | ۚ ۚ |
| 20:90 | Taa-Haa | 17 | 16 | ۖ |
| 20:93 | Taa-Haa | 5 | 4 | ۖ |
| 20:94 | Taa-Haa | 19 | 18 | ۖ |
| 20:97 | Taa-Haa | 31 | 28 | ۖ ۖ ۖ |
| 20:98 | Taa-Haa | 13 | 12 | ۚ |
| 20:99 | Taa-Haa | 14 | 13 | ۚ |
| 20:101 | Taa-Haa | 8 | 7 | ۖ |
| 20:102 | Taa-Haa | 9 | 8 | ۚ |
| 20:108 | Taa-Haa | 14 | 13 | ۖ |
| 20:111 | Taa-Haa | 11 | 9 | ۞ ۖ |
| 20:114 | Taa-Haa | 19 | 17 | ۗ ۖ |
| 20:121 | Taa-Haa | 16 | 15 | ۚ |
| 20:123 | Taa-Haa | 20 | 18 | ۖ ۖ |
| 20:126 | Taa-Haa | 9 | 8 | ۖ |
| 20:127 | Taa-Haa | 13 | 12 | ۚ |
| 20:128 | Taa-Haa | 18 | 17 | ۗ |
| 20:130 | Taa-Haa | 21 | 20 | ۖ |
| 20:131 | Taa-Haa | 19 | 18 | ۚ |
| 20:132 | Taa-Haa | 15 | 12 | ۖ ۖ ۗ |
| 20:133 | Taa-Haa | 14 | 13 | ۚ |
| 20:135 | Taa-Haa | 12 | 11 | ۖ |
| 21:3 | Al-Anbiyaa | 17 | 15 | ۗ ۖ |
| 21:4 | Al-Anbiyaa | 11 | 10 | ۖ |
| 21:6 | Al-Anbiyaa | 9 | 8 | ۖ |
| 21:7 | Al-Anbiyaa | 15 | 14 | ۖ |
| 21:10 | Al-Anbiyaa | 9 | 8 | ۖ |
| 21:18 | Al-Anbiyaa | 14 | 13 | ۚ |
| 21:19 | Al-Anbiyaa | 14 | 13 | ۚ |
| 21:22 | Al-Anbiyaa | 14 | 13 | ۚ |
| 21:24 | Al-Anbiyaa | 26 | 22 | ۖ ۖ ۗ ۖ |
| 21:26 | Al-Anbiyaa | 10 | 8 | ۗ ۚ |
| 21:29 | Al-Anbiyaa | 15 | 13 | ۞ ۚ |
| 21:30 | Al-Anbiyaa | 20 | 18 | ۖ ۖ |
| 21:32 | Al-Anbiyaa | 9 | 8 | ۖ |
| 21:33 | Al-Anbiyaa | 12 | 11 | ۖ |
| 21:34 | Al-Anbiyaa | 11 | 10 | ۖ |
| 21:35 | Al-Anbiyaa | 12 | 10 | ۗ ۖ |
| 21:37 | Al-Anbiyaa | 9 | 8 | ۚ |
| 21:42 | Al-Anbiyaa | 14 | 13 | ۗ |
| 21:43 | Al-Anbiyaa | 15 | 14 | ۚ |
| 21:44 | Al-Anbiyaa | 20 | 18 | ۗ ۚ |
| 21:45 | Al-Anbiyaa | 12 | 11 | ۚ |
| 21:47 | Al-Anbiyaa | 22 | 20 | ۖ ۗ |
| 21:50 | Al-Anbiyaa | 8 | 7 | ۚ |
| 21:51 | Al-Anbiyaa | 10 | 9 | ۞ |
| 21:67 | Al-Anbiyaa | 10 | 9 | ۖ |
| 21:72 | Al-Anbiyaa | 9 | 8 | ۖ |
| 21:73 | Al-Anbiyaa | 16 | 15 | ۖ |
| 21:74 | Al-Anbiyaa | 17 | 16 | ۗ |
| 21:75 | Al-Anbiyaa | 7 | 6 | ۖ |
| 21:77 | Al-Anbiyaa | 13 | 12 | ۚ |
| 21:79 | Al-Anbiyaa | 17 | 14 | ۚ ۚ ۚ |
| 21:80 | Al-Anbiyaa | 11 | 10 | ۖ |
| 21:81 | Al-Anbiyaa | 15 | 14 | ۚ |
| 21:82 | Al-Anbiyaa | 13 | 12 | ۖ |
| 21:83 | Al-Anbiyaa | 11 | 10 | ۞ |
| 21:84 | Al-Anbiyaa | 17 | 16 | ۖ |
| 21:85 | Al-Anbiyaa | 8 | 7 | ۖ |
| 21:86 | Al-Anbiyaa | 7 | 6 | ۖ |
| 21:88 | Al-Anbiyaa | 9 | 8 | ۚ |
| 21:90 | Al-Anbiyaa | 21 | 19 | ۚ ۖ |
| 21:93 | Al-Anbiyaa | 7 | 6 | ۖ |
| 21:99 | Al-Anbiyaa | 10 | 9 | ۖ |
| 21:102 | Al-Anbiyaa | 10 | 9 | ۖ |
| 21:104 | Al-Anbiyaa | 19 | 16 | ۚ ۚ ۚ |
| 21:108 | Al-Anbiyaa | 12 | 11 | ۖ |
| 21:109 | Al-Anbiyaa | 14 | 13 | ۖ |
| 21:112 | Al-Anbiyaa | 11 | 10 | ۗ |
| 22:1 | Al-Hajj | 10 | 9 | ۚ |
| 22:5 | Al-Hajj | 72 | 69 | ۚ ۖ ۚ |
| 22:9 | Al-Hajj | 17 | 15 | ۖ ۖ |
| 22:11 | Al-Hajj | 28 | 25 | ۖ ۖ ۚ |
| 22:12 | Al-Hajj | 15 | 14 | ۚ |
| 22:13 | Al-Hajj | 11 | 10 | ۚ |
| 22:14 | Al-Hajj | 18 | 17 | ۚ |
| 22:17 | Al-Hajj | 23 | 22 | ۚ |
| 22:18 | Al-Hajj | 41 | 37 | ۖ ۗ ۚ ۩ |
| 22:19 | Al-Hajj | 19 | 17 | ۞ ۖ |
| 22:23 | Al-Hajj | 23 | 22 | ۖ |
| 22:25 | Al-Hajj | 26 | 25 | ۚ |
| 22:28 | Al-Hajj | 21 | 20 | ۖ |
| 22:30 | Al-Hajj | 26 | 24 | ۗ ۖ |
| 22:31 | Al-Hajj | 22 | 21 | ۚ |
| 22:34 | Al-Hajj | 22 | 20 | ۗ ۗ |
| 22:36 | Al-Hajj | 30 | 27 | ۖ ۖ ۚ |
| 22:37 | Al-Hajj | 22 | 20 | ۚ ۗ |
| 22:38 | Al-Hajj | 15 | 13 | ۞ ۗ |
| 22:39 | Al-Hajj | 11 | 10 | ۚ |
| 22:40 | Al-Hajj | 38 | 35 | ۗ ۗ ۗ |
| 22:41 | Al-Hajj | 18 | 17 | ۗ |
| 22:44 | Al-Hajj | 13 | 11 | ۖ ۖ |
| 22:46 | Al-Hajj | 24 | 23 | ۖ |
| 22:47 | Al-Hajj | 15 | 14 | ۚ |
| 22:52 | Al-Hajj | 28 | 27 | ۗ |
| 22:53 | Al-Hajj | 17 | 16 | ۗ |
| 22:54 | Al-Hajj | 22 | 21 | ۗ |
| 22:56 | Al-Hajj | 13 | 12 | ۚ |
| 22:58 | Al-Hajj | 19 | 18 | ۚ |
| 22:59 | Al-Hajj | 8 | 7 | ۗ |
| 22:60 | Al-Hajj | 18 | 16 | ۞ ۗ |
| 22:63 | Al-Hajj | 16 | 15 | ۗ |
| 22:64 | Al-Hajj | 13 | 12 | ۗ |
| 22:65 | Al-Hajj | 28 | 27 | ۗ |
| 22:66 | Al-Hajj | 11 | 10 | ۗ |
| 22:67 | Al-Hajj | 20 | 17 | ۖ ۚ ۖ |
| 22:70 | Al-Hajj | 20 | 18 | ۗ ۚ |
| 22:71 | Al-Hajj | 19 | 18 | ۗ |
| 22:72 | Al-Hajj | 33 | 29 | ۖ ۗ ۗ ۖ |
| 22:73 | Al-Hajj | 31 | 28 | ۚ ۖ ۚ |
| 22:74 | Al-Hajj | 10 | 9 | ۗ |
| 22:75 | Al-Hajj | 12 | 11 | ۚ |
| 22:76 | Al-Hajj | 11 | 10 | ۗ |
| 22:77 | Al-Hajj | 12 | 11 | ۩ |
| 22:78 | Al-Hajj | 49 | 44 | ۚ ۚ ۚ ۚ ۖ |
| 23:14 | Al-Muminoon | 22 | 21 | ۚ |
| 23:18 | Al-Muminoon | 14 | 13 | ۖ |
| 23:21 | Al-Muminoon | 16 | 15 | ۖ |
| 23:23 | Al-Muminoon | 17 | 16 | ۖ |
| 23:27 | Al-Muminoon | 35 | 32 | ۙ ۖ ۖ |
| 23:32 | Al-Muminoon | 15 | 14 | ۖ |
| 23:36 | Al-Muminoon | 5 | 4 | ۞ |
| 23:41 | Al-Muminoon | 9 | 8 | ۚ |
| 23:44 | Al-Muminoon | 22 | 19 | ۖ ۚ ۚ |
| 23:51 | Al-Muminoon | 12 | 11 | ۖ |
| 23:53 | Al-Muminoon | 10 | 9 | ۖ |
| 23:56 | Al-Muminoon | 8 | 7 | ۚ |
| 23:62 | Al-Muminoon | 14 | 12 | ۖ ۚ |
| 23:65 | Al-Muminoon | 8 | 7 | ۖ |
| 23:70 | Al-Muminoon | 11 | 10 | ۚ |
| 23:71 | Al-Muminoon | 17 | 16 | ۚ |
| 23:72 | Al-Muminoon | 10 | 9 | ۖ |
| 23:75 | Al-Muminoon | 12 | 11 | ۞ |
| 23:78 | Al-Muminoon | 11 | 10 | ۚ |
| 23:80 | Al-Muminoon | 11 | 10 | ۚ |
| 23:85 | Al-Muminoon | 6 | 5 | ۚ |
| 23:87 | Al-Muminoon | 6 | 5 | ۚ |
| 23:89 | Al-Muminoon | 6 | 5 | ۚ |
| 23:91 | Al-Muminoon | 26 | 24 | ۚ ۚ |
| 23:96 | Al-Muminoon | 10 | 9 | ۚ |
| 23:100 | Al-Muminoon | 19 | 16 | ۚ ۚ ۖ |
| 23:114 | Al-Muminoon | 10 | 9 | ۖ |
| 23:116 | Al-Muminoon | 12 | 11 | ۖ |
| 23:117 | Al-Muminoon | 19 | 18 | ۚ |
| 24:2 | An-Noor | 28 | 26 | ۖ ۖ |
| 24:3 | An-Noor | 19 | 18 | ۚ |
| 24:4 | An-Noor | 20 | 19 | ۚ |
| 24:6 | An-Noor | 18 | 17 | ۙ |
| 24:8 | An-Noor | 12 | 11 | ۙ |
| 24:11 | An-Noor | 32 | 28 | ۚ ۖ ۚ ۚ |
| 24:13 | An-Noor | 15 | 14 | ۚ |
| 24:18 | An-Noor | 8 | 7 | ۚ |
| 24:19 | An-Noor | 21 | 20 | ۚ |
| 24:21 | An-Noor | 38 | 34 | ۞ ۚ ۚ ۗ |
| 24:22 | An-Noor | 29 | 26 | ۖ ۗ ۗ |
| 24:26 | An-Noor | 19 | 16 | ۖ ۚ ۖ |
| 24:27 | An-Noor | 19 | 18 | ۚ |
| 24:28 | An-Noor | 25 | 22 | ۖ ۖ ۚ |
| 24:29 | An-Noor | 18 | 17 | ۚ |
| 24:30 | An-Noor | 17 | 15 | ۚ ۗ |
| 24:31 | An-Noor | 82 | 78 | ۖ ۖ ۖ ۚ |
| 24:32 | An-Noor | 19 | 17 | ۚ ۗ |
| 24:33 | An-Noor | 52 | 48 | ۗ ۖ ۚ ۚ |
| 24:35 | An-Noor | 56 | 48 | ۞ ۚ ۖ ۖ ۚ ۗ ۚ ۗ |
| 24:37 | An-Noor | 20 | 19 | ۙ |
| 24:38 | An-Noor | 15 | 14 | ۗ |
| 24:39 | An-Noor | 23 | 22 | ۗ |
| 24:40 | An-Noor | 35 | 33 | ۚ ۗ |
| 24:41 | An-Noor | 23 | 21 | ۖ ۗ |
| 24:42 | An-Noor | 8 | 7 | ۖ |
| 24:43 | An-Noor | 39 | 38 | ۖ |
| 24:44 | An-Noor | 11 | 10 | ۚ |
| 24:45 | An-Noor | 34 | 31 | ۖ ۚ ۚ |
| 24:46 | An-Noor | 12 | 11 | ۚ |
| 24:47 | An-Noor | 16 | 15 | ۚ |
| 24:50 | An-Noor | 17 | 16 | ۚ |
| 24:51 | An-Noor | 19 | 18 | ۚ |
| 24:53 | An-Noor | 21 | 17 | ۞ ۖ ۖ ۚ |
| 24:54 | An-Noor | 26 | 23 | ۖ ۖ ۚ |
| 24:55 | An-Noor | 40 | 38 | ۚ ۚ |
| 24:57 | An-Noor | 13 | 11 | ۚ ۖ |
| 24:58 | An-Noor | 55 | 49 | ۚ ۚ ۚ ۚ ۚ ۗ |
| 24:59 | An-Noor | 21 | 19 | ۚ ۗ |
| 24:60 | An-Noor | 25 | 23 | ۖ ۗ |
| 24:61 | An-Noor | 79 | 76 | ۚ ۚ ۚ |
| 24:62 | An-Noor | 42 | 39 | ۚ ۚ ۚ |
| 24:63 | An-Noor | 29 | 27 | ۚ ۚ |
| 24:64 | An-Noor | 24 | 22 | ۖ ۗ |
| 25:4 | Al-Furqaan | 17 | 16 | ۖ |
| 25:6 | Al-Furqaan | 13 | 12 | ۚ |
| 25:7 | Al-Furqaan | 17 | 16 | ۙ |
| 25:8 | Al-Furqaan | 18 | 17 | ۚ |
| 25:11 | Al-Furqaan | 9 | 8 | ۖ |
| 25:15 | Al-Furqaan | 14 | 13 | ۚ |
| 25:16 | Al-Furqaan | 11 | 10 | ۚ |
| 25:19 | Al-Furqaan | 16 | 15 | ۚ |
| 25:20 | Al-Furqaan | 22 | 20 | ۗ ۗ |
| 25:21 | Al-Furqaan | 21 | 19 | ۞ ۗ |
| 25:26 | Al-Furqaan | 10 | 9 | ۚ |
| 25:29 | Al-Furqaan | 12 | 11 | ۗ |
| 25:31 | Al-Furqaan | 12 | 11 | ۗ |
| 25:32 | Al-Furqaan | 17 | 15 | ۚ ۖ |
| 25:37 | Al-Furqaan | 14 | 13 | ۖ |
| 25:39 | Al-Furqaan | 8 | 7 | ۖ |
| 25:40 | Al-Furqaan | 18 | 16 | ۚ ۚ |
| 25:42 | Al-Furqaan | 18 | 17 | ۚ |
| 25:44 | Al-Furqaan | 17 | 15 | ۚ ۖ |
| 25:48 | Al-Furqaan | 14 | 13 | ۚ |
| 25:53 | Al-Furqaan | 16 | 15 | ۞ |
| 25:54 | Al-Furqaan | 13 | 12 | ۗ |
| 25:55 | Al-Furqaan | 15 | 14 | ۗ |
| 25:58 | Al-Furqaan | 14 | 13 | ۚ |
| 25:59 | Al-Furqaan | 18 | 17 | ۚ |
| 25:60 | Al-Furqaan | 14 | 13 | ۩ |
| 25:65 | Al-Furqaan | 12 | 11 | ۖ |
| 25:68 | Al-Furqaan | 23 | 22 | ۚ |
| 25:70 | Al-Furqaan | 17 | 16 | ۗ |
| 25:76 | Al-Furqaan | 6 | 5 | ۚ |
| 25:77 | Al-Furqaan | 13 | 12 | ۖ |
| 26:8 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:11 | Ash-Shu'araa | 5 | 4 | ۚ |
| 26:15 | Ash-Shu'araa | 9 | 7 | ۖ ۖ |
| 26:24 | Ash-Shu'araa | 10 | 9 | ۖ |
| 26:28 | Ash-Shu'araa | 10 | 9 | ۖ |
| 26:49 | Ash-Shu'araa | 23 | 21 | ۖ ۚ |
| 26:50 | Ash-Shu'araa | 8 | 7 | ۖ |
| 26:52 | Ash-Shu'araa | 9 | 8 | ۞ |
| 26:62 | Ash-Shu'araa | 7 | 6 | ۖ |
| 26:63 | Ash-Shu'araa | 14 | 13 | ۖ |
| 26:67 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:103 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:109 | Ash-Shu'araa | 12 | 11 | ۖ |
| 26:111 | Ash-Shu'araa | 6 | 5 | ۞ |
| 26:113 | Ash-Shu'araa | 8 | 7 | ۖ |
| 26:121 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:127 | Ash-Shu'araa | 12 | 11 | ۖ |
| 26:139 | Ash-Shu'araa | 12 | 10 | ۗ ۖ |
| 26:145 | Ash-Shu'araa | 12 | 11 | ۖ |
| 26:158 | Ash-Shu'araa | 12 | 10 | ۗ ۖ |
| 26:164 | Ash-Shu'araa | 12 | 11 | ۖ |
| 26:166 | Ash-Shu'araa | 12 | 11 | ۚ |
| 26:173 | Ash-Shu'araa | 7 | 6 | ۖ |
| 26:174 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:180 | Ash-Shu'araa | 12 | 11 | ۖ |
| 26:181 | Ash-Shu'araa | 7 | 6 | ۞ |
| 26:189 | Ash-Shu'araa | 11 | 10 | ۚ |
| 26:190 | Ash-Shu'araa | 9 | 8 | ۖ |
| 26:227 | Ash-Shu'araa | 20 | 19 | ۗ |
| 27:1 | An-Naml | 7 | 6 | ۚ |
| 27:10 | An-Naml | 21 | 19 | ۚ ۚ |
| 27:12 | An-Naml | 21 | 19 | ۖ ۚ |
| 27:14 | An-Naml | 12 | 11 | ۚ |
| 27:15 | An-Naml | 16 | 15 | ۖ |
| 27:16 | An-Naml | 20 | 18 | ۖ ۖ |
| 27:26 | An-Naml | 9 | 8 | ۩ |
| 27:27 | An-Naml | 8 | 7 | ۞ |
| 27:34 | An-Naml | 14 | 13 | ۖ |
| 27:39 | An-Naml | 17 | 16 | ۖ |
| 27:40 | An-Naml | 41 | 38 | ۚ ۖ ۖ |
| 27:42 | An-Naml | 16 | 14 | ۖ ۚ |
| 27:43 | An-Naml | 13 | 12 | ۖ |
| 27:44 | An-Naml | 31 | 28 | ۖ ۚ ۗ |
| 27:46 | An-Naml | 13 | 12 | ۖ |
| 27:47 | An-Naml | 15 | 13 | ۚ ۖ |
| 27:52 | An-Naml | 12 | 11 | ۗ |
| 27:55 | An-Naml | 12 | 11 | ۚ |
| 27:56 | An-Naml | 17 | 15 | ۞ ۖ |
| 27:58 | An-Naml | 7 | 6 | ۖ |
| 27:59 | An-Naml | 13 | 12 | ۗ |
| 27:60 | An-Naml | 29 | 27 | ۗ ۚ |
| 27:61 | An-Naml | 23 | 21 | ۗ ۚ |
| 27:62 | An-Naml | 18 | 16 | ۗ ۚ |
| 27:63 | An-Naml | 22 | 20 | ۗ ۚ |
| 27:64 | An-Naml | 21 | 19 | ۗ ۚ |
| 27:65 | An-Naml | 15 | 14 | ۚ |
| 27:66 | An-Naml | 16 | 14 | ۚ ۖ |
| 27:78 | An-Naml | 9 | 8 | ۚ |
| 27:79 | An-Naml | 8 | 7 | ۖ |
| 27:81 | An-Naml | 15 | 14 | ۖ |
| 27:82 | An-Naml | 17 | 16 | ۞ |
| 27:86 | An-Naml | 16 | 15 | ۚ |
| 27:87 | An-Naml | 19 | 18 | ۚ |
| 27:88 | An-Naml | 20 | 18 | ۚ ۚ |
| 27:91 | An-Naml | 18 | 17 | ۖ |
| 27:92 | An-Naml | 17 | 15 | ۖ ۖ |
| 27:93 | An-Naml | 12 | 11 | ۚ |
| 28:4 | Al-Qasas | 20 | 19 | ۚ |
| 28:7 | Al-Qasas | 24 | 22 | ۖ ۖ |
| 28:8 | Al-Qasas | 14 | 13 | ۗ |
| 28:9 | Al-Qasas | 19 | 18 | ۖ |
| 28:10 | Al-Qasas | 18 | 17 | ۖ |
| 28:11 | Al-Qasas | 11 | 10 | ۖ |
| 28:12 | Al-Qasas | 17 | 16 | ۞ |
| 28:14 | Al-Qasas | 11 | 10 | ۚ |
| 28:15 | Al-Qasas | 41 | 38 | ۖ ۖ ۖ |
| 28:16 | Al-Qasas | 14 | 13 | ۚ |
| 28:18 | Al-Qasas | 17 | 16 | ۚ |
| 28:19 | Al-Qasas | 33 | 32 | ۖ |
| 28:21 | Al-Qasas | 11 | 10 | ۖ |
| 28:23 | Al-Qasas | 30 | 27 | ۖ ۖ ۖ |
| 28:25 | Al-Qasas | 28 | 26 | ۚ ۖ |
| 28:26 | Al-Qasas | 11 | 10 | ۖ |
| 28:27 | Al-Qasas | 32 | 29 | ۖ ۖ ۚ |
| 28:28 | Al-Qasas | 17 | 15 | ۖ ۖ |
| 28:29 | Al-Qasas | 28 | 27 | ۞ |
| 28:31 | Al-Qasas | 22 | 19 | ۖ ۚ ۖ |
| 28:32 | Al-Qasas | 27 | 25 | ۖ ۚ |
| 28:34 | Al-Qasas | 15 | 14 | ۖ |
| 28:35 | Al-Qasas | 16 | 15 | ۚ |
| 28:37 | Al-Qasas | 19 | 18 | ۖ |
| 28:40 | Al-Qasas | 11 | 10 | ۖ |
| 28:41 | Al-Qasas | 10 | 9 | ۖ |
| 28:42 | Al-Qasas | 11 | 10 | ۖ |
| 28:45 | Al-Qasas | 19 | 18 | ۚ |
| 28:48 | Al-Qasas | 28 | 26 | ۚ ۖ |
| 28:50 | Al-Qasas | 25 | 23 | ۚ ۚ |
| 28:51 | Al-Qasas | 7 | 6 | ۞ |
| 28:56 | Al-Qasas | 14 | 13 | ۚ |
| 28:57 | Al-Qasas | 26 | 25 | ۚ |
| 28:58 | Al-Qasas | 19 | 17 | ۖ ۖ |
| 28:59 | Al-Qasas | 21 | 20 | ۚ |
| 28:60 | Al-Qasas | 17 | 15 | ۚ ۚ |
| 28:63 | Al-Qasas | 20 | 18 | ۖ ۖ |
| 28:64 | Al-Qasas | 14 | 13 | ۚ |
| 28:68 | Al-Qasas | 16 | 14 | ۗ ۚ |
| 28:70 | Al-Qasas | 17 | 15 | ۖ ۖ |
| 28:71 | Al-Qasas | 20 | 19 | ۖ |
| 28:72 | Al-Qasas | 22 | 21 | ۖ |
| 28:76 | Al-Qasas | 32 | 29 | ۞ ۖ ۖ |
| 28:77 | Al-Qasas | 30 | 26 | ۖ ۖ ۖ ۖ |
| 28:78 | Al-Qasas | 30 | 28 | ۚ ۚ |
| 28:79 | Al-Qasas | 21 | 20 | ۖ |
| 28:82 | Al-Qasas | 28 | 26 | ۖ ۖ |
| 28:83 | Al-Qasas | 15 | 14 | ۚ |
| 28:84 | Al-Qasas | 19 | 18 | ۖ |
| 28:85 | Al-Qasas | 20 | 19 | ۚ |
| 28:86 | Al-Qasas | 16 | 15 | ۖ |
| 28:87 | Al-Qasas | 18 | 16 | ۖ ۖ |
| 28:88 | Al-Qasas | 22 | 19 | ۘ ۚ ۚ |
| 29:3 | Al-Ankaboot | 12 | 11 | ۖ |
| 29:4 | Al-Ankaboot | 11 | 10 | ۚ |
| 29:5 | Al-Ankaboot | 13 | 12 | ۚ |
| 29:6 | Al-Ankaboot | 11 | 10 | ۚ |
| 29:8 | Al-Ankaboot | 23 | 21 | ۖ ۚ |
| 29:10 | Al-Ankaboot | 32 | 31 | ۚ |
| 29:12 | Al-Ankaboot | 19 | 18 | ۖ |
| 29:13 | Al-Ankaboot | 12 | 11 | ۖ |
| 29:16 | Al-Ankaboot | 14 | 13 | ۖ |
| 29:17 | Al-Ankaboot | 29 | 27 | ۚ ۖ |
| 29:18 | Al-Ankaboot | 14 | 13 | ۖ |
| 29:19 | Al-Ankaboot | 14 | 13 | ۚ |
| 29:20 | Al-Ankaboot | 21 | 19 | ۚ ۚ |
| 29:21 | Al-Ankaboot | 9 | 8 | ۖ |
| 29:22 | Al-Ankaboot | 18 | 17 | ۖ |
| 29:24 | Al-Ankaboot | 21 | 20 | ۚ |
| 29:25 | Al-Ankaboot | 28 | 27 | ۖ |
| 29:26 | Al-Ankaboot | 15 | 12 | ۞ ۘ ۖ |
| 29:27 | Al-Ankaboot | 19 | 18 | ۖ |
| 29:29 | Al-Ankaboot | 24 | 23 | ۖ |
| 29:31 | Al-Ankaboot | 16 | 15 | ۖ |
| 29:32 | Al-Ankaboot | 18 | 16 | ۚ ۖ |
| 29:33 | Al-Ankaboot | 24 | 23 | ۖ |
| 29:38 | Al-Ankaboot | 17 | 16 | ۖ |
| 29:39 | Al-Ankaboot | 14 | 13 | ۖ |
| 29:40 | Al-Ankaboot | 30 | 28 | ۖ ۚ |
| 29:41 | Al-Ankaboot | 21 | 19 | ۖ ۖ |
| 29:42 | Al-Ankaboot | 13 | 12 | ۚ |
| 29:43 | Al-Ankaboot | 9 | 8 | ۖ |
| 29:44 | Al-Ankaboot | 11 | 10 | ۚ |
| 29:45 | Al-Ankaboot | 24 | 21 | ۖ ۗ ۗ |
| 29:46 | Al-Ankaboot | 27 | 25 | ۞ ۖ |
| 29:47 | Al-Ankaboot | 22 | 19 | ۚ ۖ ۚ |
| 29:48 | Al-Ankaboot | 14 | 13 | ۖ |
| 29:49 | Al-Ankaboot | 15 | 14 | ۚ |
| 29:50 | Al-Ankaboot | 17 | 16 | ۖ |
| 29:51 | Al-Ankaboot | 16 | 15 | ۚ |
| 29:52 | Al-Ankaboot | 21 | 19 | ۖ ۗ |
| 29:53 | Al-Ankaboot | 13 | 12 | ۚ |
| 29:57 | Al-Ankaboot | 8 | 7 | ۖ |
| 29:58 | Al-Ankaboot | 18 | 17 | ۚ |
| 29:60 | Al-Ankaboot | 13 | 12 | ۚ |
| 29:61 | Al-Ankaboot | 14 | 13 | ۖ |
| 29:62 | Al-Ankaboot | 15 | 14 | ۚ |
| 29:63 | Al-Ankaboot | 24 | 22 | ۚ ۚ |
| 29:64 | Al-Ankaboot | 17 | 15 | ۚ ۚ |
| 29:66 | Al-Ankaboot | 7 | 6 | ۖ |
| 29:67 | Al-Ankaboot | 16 | 15 | ۚ |
| 29:68 | Al-Ankaboot | 18 | 17 | ۚ |
| 29:69 | Al-Ankaboot | 10 | 9 | ۚ |
| 30:4 | Ar-Room | 14 | 12 | ۗ ۚ |
| 30:5 | Ar-Room | 10 | 8 | ۚ ۖ |
| 30:6 | Ar-Room | 12 | 11 | ۖ |
| 30:8 | Ar-Room | 24 | 22 | ۗ ۗ |
| 30:9 | Ar-Room | 34 | 32 | ۚ ۖ |
| 30:19 | Ar-Room | 15 | 14 | ۚ |
| 30:21 | Ar-Room | 21 | 20 | ۚ |
| 30:22 | Ar-Room | 14 | 13 | ۚ |
| 30:23 | Ar-Room | 15 | 14 | ۚ |
| 30:24 | Ar-Room | 22 | 21 | ۚ |
| 30:25 | Ar-Room | 17 | 16 | ۚ |
| 30:26 | Ar-Room | 9 | 8 | ۖ |
| 30:27 | Ar-Room | 20 | 18 | ۚ ۚ |
| 30:28 | Ar-Room | 29 | 27 | ۖ ۚ |
| 30:29 | Ar-Room | 18 | 16 | ۖ ۖ |
| 30:30 | Ar-Room | 25 | 22 | ۚ ۚ ۚ |
| 30:31 | Ar-Room | 10 | 9 | ۞ |
| 30:32 | Ar-Room | 12 | 11 | ۖ |
| 30:34 | Ar-Room | 7 | 6 | ۚ |
| 30:36 | Ar-Room | 16 | 15 | ۖ |
| 30:37 | Ar-Room | 16 | 15 | ۚ |
| 30:38 | Ar-Room | 18 | 16 | ۚ ۖ |
| 30:39 | Ar-Room | 23 | 22 | ۖ |
| 30:40 | Ar-Room | 24 | 22 | ۖ ۚ |
| 30:42 | Ar-Room | 15 | 14 | ۚ |
| 30:43 | Ar-Room | 17 | 16 | ۖ |
| 30:44 | Ar-Room | 10 | 9 | ۖ |
| 30:45 | Ar-Room | 12 | 11 | ۚ |
| 30:47 | Ar-Room | 19 | 18 | ۖ |
| 30:48 | Ar-Room | 29 | 28 | ۖ |
| 30:50 | Ar-Room | 21 | 19 | ۚ ۖ |
| 30:53 | Ar-Room | 15 | 14 | ۖ |
| 30:54 | Ar-Room | 27 | 24 | ۞ ۚ ۖ |
| 30:55 | Ar-Room | 13 | 12 | ۚ |
| 30:56 | Ar-Room | 21 | 20 | ۖ |
| 30:58 | Ar-Room | 20 | 19 | ۚ |
| 30:60 | Ar-Room | 11 | 10 | ۖ |
| 31:5 | Luqman | 9 | 8 | ۖ |
| 31:6 | Luqman | 19 | 18 | ۚ |
| 31:7 | Luqman | 17 | 16 | ۖ |
| 31:9 | Luqman | 10 | 8 | ۖ ۚ |
| 31:10 | Luqman | 29 | 27 | ۖ ۚ |
| 31:11 | Luqman | 15 | 14 | ۚ |
| 31:12 | Luqman | 20 | 18 | ۚ ۖ |
| 31:13 | Luqman | 15 | 14 | ۖ |
| 31:15 | Luqman | 32 | 29 | ۖ ۖ ۚ |
| 31:16 | Luqman | 25 | 24 | ۚ |
| 31:17 | Luqman | 18 | 17 | ۖ |
| 31:18 | Luqman | 17 | 16 | ۖ |
| 31:19 | Luqman | 12 | 11 | ۚ |
| 31:20 | Luqman | 31 | 30 | ۗ |
| 31:21 | Luqman | 22 | 21 | ۚ |
| 31:22 | Luqman | 17 | 15 | ۞ ۗ |
| 31:23 | Luqman | 17 | 15 | ۚ ۚ |
| 31:25 | Luqman | 17 | 15 | ۚ ۚ |
| 31:26 | Luqman | 11 | 10 | ۚ |
| 31:27 | Luqman | 22 | 21 | ۗ |
| 31:28 | Luqman | 12 | 11 | ۗ |
| 31:31 | Luqman | 20 | 19 | ۚ |
| 31:32 | Luqman | 23 | 22 | ۚ |
| 31:33 | Luqman | 32 | 30 | ۚ ۖ |
| 31:34 | Luqman | 30 | 27 | ۖ ۖ ۚ |
| 32:3 | As-Sajda | 19 | 18 | ۚ |
| 32:4 | As-Sajda | 26 | 24 | ۖ ۚ |
| 32:7 | As-Sajda | 11 | 10 | ۖ |
| 32:9 | As-Sajda | 16 | 14 | ۖ ۚ |
| 32:10 | As-Sajda | 15 | 14 | ۚ |
| 32:11 | As-Sajda | 12 | 11 | ۞ |
| 32:14 | As-Sajda | 15 | 14 | ۖ |
| 32:15 | As-Sajda | 16 | 15 | ۩ |
| 32:18 | As-Sajda | 9 | 8 | ۚ |
| 32:20 | As-Sajda | 22 | 21 | ۖ |
| 32:22 | As-Sajda | 14 | 13 | ۚ |
| 32:23 | As-Sajda | 15 | 14 | ۖ |
| 32:24 | As-Sajda | 11 | 10 | ۖ |
| 32:26 | As-Sajda | 20 | 18 | ۚ ۖ |
| 32:27 | As-Sajda | 18 | 17 | ۖ |
| 33:1 | Al-Ahzaab | 14 | 13 | ۗ |
| 33:2 | Al-Ahzaab | 13 | 12 | ۚ |
| 33:3 | Al-Ahzaab | 7 | 6 | ۚ |
| 33:4 | Al-Ahzaab | 32 | 28 | ۚ ۚ ۚ ۖ |
| 33:5 | Al-Ahzaab | 31 | 28 | ۚ ۚ ۚ |
| 33:6 | Al-Ahzaab | 32 | 29 | ۖ ۗ ۚ |
| 33:7 | Al-Ahzaab | 18 | 17 | ۖ |
| 33:8 | Al-Ahzaab | 9 | 8 | ۚ |
| 33:9 | Al-Ahzaab | 22 | 21 | ۚ |
| 33:13 | Al-Ahzaab | 27 | 25 | ۚ ۖ |
| 33:15 | Al-Ahzaab | 14 | 13 | ۚ |
| 33:17 | Al-Ahzaab | 25 | 24 | ۚ |
| 33:18 | Al-Ahzaab | 16 | 14 | ۞ ۖ |
| 33:19 | Al-Ahzaab | 39 | 35 | ۖ ۖ ۚ ۚ |
| 33:20 | Al-Ahzaab | 25 | 23 | ۖ ۖ |
| 33:22 | Al-Ahzaab | 19 | 18 | ۚ |
| 33:23 | Al-Ahzaab | 20 | 18 | ۖ ۖ |
| 33:24 | Al-Ahzaab | 17 | 16 | ۚ |
| 33:25 | Al-Ahzaab | 18 | 16 | ۚ ۚ |
| 33:27 | Al-Ahzaab | 14 | 13 | ۚ |
| 33:30 | Al-Ahzaab | 17 | 16 | ۚ |
| 33:31 | Al-Ahzaab | 15 | 14 | ۞ |
| 33:32 | Al-Ahzaab | 20 | 19 | ۚ |
| 33:33 | Al-Ahzaab | 27 | 25 | ۖ ۚ |
| 33:34 | Al-Ahzaab | 15 | 14 | ۚ |
| 33:36 | Al-Ahzaab | 25 | 24 | ۗ |
| 33:37 | Al-Ahzaab | 50 | 48 | ۖ ۚ |
| 33:38 | Al-Ahzaab | 24 | 22 | ۖ ۚ |
| 33:39 | Al-Ahzaab | 14 | 13 | ۗ |
| 33:40 | Al-Ahzaab | 18 | 17 | ۗ |
| 33:43 | Al-Ahzaab | 14 | 13 | ۚ |
| 33:44 | Al-Ahzaab | 9 | 8 | ۚ |
| 33:48 | Al-Ahzaab | 13 | 12 | ۚ |
| 33:49 | Al-Ahzaab | 23 | 22 | ۖ |
| 33:50 | Al-Ahzaab | 63 | 61 | ۗ ۗ |
| 33:51 | Al-Ahzaab | 40 | 35 | ۞ ۖ ۚ ۚ ۚ |
| 33:52 | Al-Ahzaab | 26 | 25 | ۗ |
| 33:53 | Al-Ahzaab | 75 | 69 | ۚ ۖ ۚ ۚ ۚ ۚ |
| 33:55 | Al-Ahzaab | 32 | 30 | ۗ ۚ |
| 33:56 | Al-Ahzaab | 14 | 13 | ۚ |
| 33:59 | Al-Ahzaab | 23 | 21 | ۚ ۗ |
| 33:60 | Al-Ahzaab | 20 | 19 | ۞ |
| 33:61 | Al-Ahzaab | 7 | 6 | ۖ |
| 33:62 | Al-Ahzaab | 13 | 12 | ۖ |
| 33:63 | Al-Ahzaab | 17 | 15 | ۖ ۚ |
| 33:65 | Al-Ahzaab | 9 | 8 | ۖ |
| 33:69 | Al-Ahzaab | 17 | 16 | ۚ |
| 33:71 | Al-Ahzaab | 15 | 14 | ۗ |
| 33:72 | Al-Ahzaab | 19 | 18 | ۖ |
| 33:73 | Al-Ahzaab | 16 | 15 | ۗ |
| 34:1 | Saba | 18 | 17 | ۚ |
| 34:2 | Saba | 19 | 18 | ۚ |
| 34:3 | Saba | 34 | 32 | ۖ ۖ |
| 34:4 | Saba | 11 | 10 | ۚ |
| 34:8 | Saba | 17 | 16 | ۗ |
| 34:9 | Saba | 31 | 29 | ۚ ۚ |
| 34:10 | Saba | 15 | 12 | ۞ ۖ ۖ |
| 34:11 | Saba | 14 | 12 | ۖ ۖ |
| 34:12 | Saba | 30 | 27 | ۖ ۖ ۖ |
| 34:13 | Saba | 21 | 19 | ۚ ۚ |
| 34:14 | Saba | 28 | 27 | ۖ |
| 34:15 | Saba | 23 | 20 | ۖ ۖ ۚ |
| 34:17 | Saba | 9 | 8 | ۖ |
| 34:18 | Saba | 18 | 17 | ۖ |
| 34:19 | Saba | 20 | 19 | ۚ |
| 34:21 | Saba | 22 | 21 | ۗ |
| 34:22 | Saba | 27 | 26 | ۖ |
| 34:23 | Saba | 25 | 22 | ۚ ۖ ۖ |
| 34:24 | Saba | 20 | 17 | ۞ ۖ ۖ |
| 34:27 | Saba | 14 | 12 | ۖ ۚ |
| 34:31 | Saba | 33 | 32 | ۗ |
| 34:32 | Saba | 16 | 15 | ۖ |
| 34:33 | Saba | 36 | 34 | ۚ ۚ |
| 34:39 | Saba | 22 | 20 | ۚ ۖ |
| 34:41 | Saba | 15 | 13 | ۖ ۖ |
| 34:43 | Saba | 35 | 34 | ۚ |
| 34:44 | Saba | 12 | 11 | ۖ |
| 34:45 | Saba | 15 | 14 | ۖ |
| 34:46 | Saba | 28 | 24 | ۞ ۖ ۚ ۚ |
| 34:47 | Saba | 19 | 17 | ۖ ۖ |
| 34:50 | Saba | 18 | 16 | ۖ ۚ |
| 34:53 | Saba | 11 | 10 | ۖ |
| 34:54 | Saba | 16 | 15 | ۚ |
| 35:1 | Faatir | 26 | 24 | ۚ ۚ |
| 35:2 | Faatir | 21 | 19 | ۖ ۚ |
| 35:3 | Faatir | 24 | 21 | ۚ ۚ ۖ |
| 35:4 | Faatir | 12 | 11 | ۚ |
| 35:5 | Faatir | 16 | 14 | ۖ ۖ |
| 35:6 | Faatir | 14 | 13 | ۚ |
| 35:7 | Faatir | 14 | 13 | ۖ |
| 35:8 | Faatir | 28 | 25 | ۖ ۖ ۚ |
| 35:9 | Faatir | 18 | 17 | ۚ |
| 35:10 | Faatir | 27 | 24 | ۚ ۚ ۖ |
| 35:11 | Faatir | 37 | 34 | ۚ ۚ ۚ |
| 35:12 | Faatir | 30 | 28 | ۖ ۖ |
| 35:13 | Faatir | 30 | 28 | ۚ ۚ |
| 35:14 | Faatir | 20 | 18 | ۖ ۚ |
| 35:15 | Faatir | 12 | 10 | ۞ ۖ |
| 35:18 | Faatir | 38 | 34 | ۚ ۗ ۚ ۚ |
| 35:22 | Faatir | 18 | 16 | ۚ ۖ |
| 35:24 | Faatir | 13 | 12 | ۚ |
| 35:26 | Faatir | 8 | 7 | ۖ |
| 35:27 | Faatir | 23 | 22 | ۚ |
| 35:28 | Faatir | 19 | 17 | ۗ ۗ |
| 35:30 | Faatir | 9 | 8 | ۚ |
| 35:31 | Faatir | 17 | 16 | ۗ |
| 35:32 | Faatir | 23 | 21 | ۖ ۚ |
| 35:33 | Faatir | 14 | 13 | ۖ |
| 35:34 | Faatir | 12 | 11 | ۖ |
| 35:36 | Faatir | 19 | 18 | ۚ |
| 35:37 | Faatir | 27 | 25 | ۚ ۖ |
| 35:38 | Faatir | 11 | 10 | ۚ |
| 35:39 | Faatir | 27 | 24 | ۚ ۖ ۖ |
| 35:40 | Faatir | 34 | 33 | ۚ |
| 35:41 | Faatir | 22 | 19 | ۞ ۚ ۚ |
| 35:42 | Faatir | 20 | 19 | ۖ |
| 35:43 | Faatir | 30 | 26 | ۚ ۚ ۚ ۖ |
| 35:44 | Faatir | 32 | 30 | ۚ ۚ |
| 35:45 | Faatir | 26 | 25 | ۖ |
| 36:11 | Yaseen | 13 | 12 | ۖ |
| 36:12 | Yaseen | 15 | 14 | ۚ |
| 36:18 | Yaseen | 13 | 12 | ۖ |
| 36:19 | Yaseen | 11 | 9 | ۚ ۚ |
| 36:26 | Yaseen | 8 | 7 | ۖ |
| 36:28 | Yaseen | 14 | 13 | ۞ |
| 36:30 | Yaseen | 12 | 11 | ۚ |
| 36:35 | Yaseen | 9 | 8 | ۖ |
| 36:38 | Yaseen | 9 | 8 | ۚ |
| 36:40 | Yaseen | 16 | 15 | ۚ |
| 36:52 | Yaseen | 14 | 12 | ۜ ۗ |
| 36:60 | Yaseen | 15 | 13 | ۞ ۖ |
| 36:61 | Yaseen | 6 | 5 | ۚ |
| 36:62 | Yaseen | 9 | 8 | ۖ |
| 36:68 | Yaseen | 8 | 7 | ۖ |
| 36:69 | Yaseen | 13 | 12 | ۚ |
| 36:73 | Yaseen | 7 | 6 | ۖ |
| 36:76 | Yaseen | 10 | 9 | ۘ |
| 36:78 | Yaseen | 12 | 11 | ۖ |
| 36:79 | Yaseen | 11 | 10 | ۖ |
| 36:81 | Yaseen | 15 | 14 | ۚ |
| 37:9 | As-Saaffaat | 5 | 4 | ۖ |
| 37:11 | As-Saaffaat | 13 | 12 | ۚ |
| 37:22 | As-Saaffaat | 8 | 7 | ۞ |
| 37:24 | As-Saaffaat | 4 | 3 | ۖ |
| 37:30 | As-Saaffaat | 11 | 10 | ۖ |
| 37:31 | As-Saaffaat | 7 | 6 | ۖ |
| 37:42 | As-Saaffaat | 4 | 3 | ۖ |
| 37:83 | As-Saaffaat | 5 | 4 | ۞ |
| 37:102 | As-Saaffaat | 28 | 26 | ۚ ۖ |
| 37:105 | As-Saaffaat | 8 | 7 | ۚ |
| 37:113 | As-Saaffaat | 11 | 10 | ۚ |
| 37:138 | As-Saaffaat | 4 | 3 | ۗ |
| 37:145 | As-Saaffaat | 5 | 4 | ۞ |
| 37:158 | As-Saaffaat | 11 | 10 | ۚ |
| 37:170 | As-Saaffaat | 5 | 4 | ۖ |
| 38:1 | Saad | 5 | 4 | ۚ |
| 38:4 | Saad | 11 | 10 | ۖ |
| 38:5 | Saad | 9 | 8 | ۖ |
| 38:6 | Saad | 13 | 12 | ۖ |
| 38:8 | Saad | 17 | 15 | ۚ ۖ |
| 38:10 | Saad | 11 | 10 | ۖ |
| 38:13 | Saad | 8 | 7 | ۚ |
| 38:17 | Saad | 12 | 11 | ۖ |
| 38:19 | Saad | 6 | 5 | ۖ |
| 38:21 | Saad | 8 | 7 | ۞ |
| 38:22 | Saad | 25 | 23 | ۖ ۖ |
| 38:24 | Saad | 35 | 32 | ۖ ۗ ۩ |
| 38:25 | Saad | 10 | 9 | ۖ |
| 38:26 | Saad | 31 | 30 | ۚ |
| 38:27 | Saad | 18 | 16 | ۚ ۚ |
| 38:30 | Saad | 9 | 7 | ۚ ۖ |
| 38:33 | Saad | 7 | 6 | ۖ |
| 38:35 | Saad | 16 | 15 | ۖ |
| 38:42 | Saad | 7 | 6 | ۖ |
| 38:44 | Saad | 17 | 14 | ۗ ۚ ۖ |
| 38:48 | Saad | 9 | 8 | ۖ |
| 38:49 | Saad | 7 | 6 | ۚ |
| 38:52 | Saad | 5 | 4 | ۞ |
| 38:55 | Saad | 6 | 5 | ۚ |
| 38:59 | Saad | 12 | 10 | ۖ ۚ |
| 38:60 | Saad | 13 | 11 | ۖ ۖ |
| 38:65 | Saad | 12 | 11 | ۖ |
| 38:75 | Saad | 15 | 14 | ۖ |
| 38:76 | Saad | 11 | 10 | ۖ |
| 39:3 | Az-Zumar | 35 | 33 | ۚ ۗ |
| 39:4 | Az-Zumar | 18 | 16 | ۚ ۖ |
| 39:5 | Az-Zumar | 27 | 23 | ۖ ۖ ۖ ۗ |
| 39:6 | Az-Zumar | 40 | 36 | ۚ ۚ ۖ ۖ |
| 39:7 | Az-Zumar | 36 | 31 | ۖ ۖ ۗ ۗ ۚ |
| 39:8 | Az-Zumar | 37 | 34 | ۞ ۚ ۖ |
| 39:9 | Az-Zumar | 26 | 24 | ۗ ۗ |
| 39:10 | Az-Zumar | 24 | 21 | ۚ ۗ ۗ |
| 39:15 | Az-Zumar | 21 | 19 | ۗ ۗ |
| 39:16 | Az-Zumar | 18 | 16 | ۚ ۚ |
| 39:17 | Az-Zumar | 13 | 12 | ۚ |
| 39:18 | Az-Zumar | 15 | 13 | ۚ ۖ |
| 39:20 | Az-Zumar | 22 | 20 | ۖ ۖ |
| 39:21 | Az-Zumar | 32 | 31 | ۚ |
| 39:22 | Az-Zumar | 22 | 20 | ۚ ۚ |
| 39:23 | Az-Zumar | 36 | 34 | ۚ ۚ |
| 39:24 | Az-Zumar | 14 | 13 | ۚ |
| 39:26 | Az-Zumar | 14 | 12 | ۖ ۚ |
| 39:29 | Az-Zumar | 21 | 19 | ۚ ۚ |
| 39:32 | Az-Zumar | 17 | 15 | ۞ ۚ |
| 39:33 | Az-Zumar | 9 | 8 | ۙ |
| 39:34 | Az-Zumar | 9 | 8 | ۚ |
| 39:36 | Az-Zumar | 17 | 15 | ۖ ۚ |
| 39:37 | Az-Zumar | 13 | 12 | ۗ |
| 39:38 | Az-Zumar | 39 | 36 | ۚ ۚ ۖ |
| 39:39 | Az-Zumar | 10 | 9 | ۖ |
| 39:41 | Az-Zumar | 21 | 18 | ۖ ۖ ۖ |
| 39:42 | Az-Zumar | 28 | 26 | ۖ ۚ |
| 39:43 | Az-Zumar | 15 | 14 | ۚ |
| 39:44 | Az-Zumar | 13 | 11 | ۖ ۖ |
| 39:45 | Az-Zumar | 19 | 18 | ۖ |
| 39:47 | Az-Zumar | 26 | 25 | ۚ |
| 39:49 | Az-Zumar | 23 | 22 | ۚ |
| 39:51 | Az-Zumar | 16 | 15 | ۚ |
| 39:52 | Az-Zumar | 16 | 15 | ۚ |
| 39:53 | Az-Zumar | 23 | 20 | ۞ ۚ ۚ |
| 39:60 | Az-Zumar | 15 | 14 | ۚ |
| 39:62 | Az-Zumar | 10 | 9 | ۖ |
| 39:63 | Az-Zumar | 12 | 11 | ۗ |
| 39:67 | Az-Zumar | 18 | 17 | ۚ |
| 39:68 | Az-Zumar | 23 | 22 | ۖ |
| 39:71 | Az-Zumar | 36 | 34 | ۖ ۚ |
| 39:72 | Az-Zumar | 10 | 9 | ۖ |
| 39:73 | Az-Zumar | 21 | 20 | ۖ |
| 39:74 | Az-Zumar | 17 | 16 | ۖ |
| 39:75 | Az-Zumar | 18 | 17 | ۖ |
| 40:3 | Ghafir | 16 | 14 | ۖ ۖ |
| 40:5 | Ghafir | 24 | 21 | ۖ ۖ ۖ |
| 40:8 | Ghafir | 17 | 16 | ۚ |
| 40:9 | Ghafir | 14 | 12 | ۚ ۚ |
| 40:12 | Ghafir | 17 | 15 | ۖ ۚ |
| 40:13 | Ghafir | 15 | 14 | ۚ |
| 40:16 | Ghafir | 18 | 15 | ۖ ۚ ۖ |
| 40:17 | Ghafir | 15 | 13 | ۚ ۚ |
| 40:18 | Ghafir | 16 | 15 | ۚ |
| 40:20 | Ghafir | 17 | 15 | ۖ ۗ |
| 40:21 | Ghafir | 32 | 30 | ۞ ۚ |
| 40:22 | Ghafir | 14 | 13 | ۚ |
| 40:25 | Ghafir | 20 | 19 | ۚ |
| 40:26 | Ghafir | 19 | 18 | ۖ |
| 40:28 | Ghafir | 42 | 39 | ۖ ۖ ۖ |
| 40:29 | Ghafir | 27 | 26 | ۚ |
| 40:31 | Ghafir | 15 | 14 | ۚ |
| 40:33 | Ghafir | 17 | 16 | ۗ |
| 40:34 | Ghafir | 32 | 30 | ۖ ۚ |
| 40:35 | Ghafir | 25 | 23 | ۖ ۚ |
| 40:37 | Ghafir | 25 | 23 | ۚ ۚ |
| 40:40 | Ghafir | 24 | 23 | ۖ |
| 40:41 | Ghafir | 10 | 9 | ۞ |
| 40:44 | Ghafir | 14 | 12 | ۚ ۚ |
| 40:45 | Ghafir | 11 | 10 | ۖ |
| 40:46 | Ghafir | 14 | 13 | ۖ |
| 40:50 | Ghafir | 19 | 16 | ۖ ۚ ۗ |
| 40:52 | Ghafir | 11 | 10 | ۖ |
| 40:56 | Ghafir | 26 | 23 | ۙ ۚ ۖ |
| 40:58 | Ghafir | 14 | 13 | ۚ |
| 40:60 | Ghafir | 14 | 13 | ۚ |
| 40:61 | Ghafir | 21 | 20 | ۚ |
| 40:62 | Ghafir | 13 | 12 | ۖ |
| 40:64 | Ghafir | 23 | 21 | ۚ ۖ |
| 40:65 | Ghafir | 15 | 14 | ۗ |
| 40:66 | Ghafir | 21 | 20 | ۞ |
| 40:67 | Ghafir | 32 | 30 | ۚ ۖ |
| 40:68 | Ghafir | 13 | 12 | ۖ |
| 40:70 | Ghafir | 10 | 9 | ۖ |
| 40:74 | Ghafir | 19 | 17 | ۖ ۚ |
| 40:76 | Ghafir | 9 | 8 | ۖ |
| 40:77 | Ghafir | 15 | 14 | ۚ |
| 40:78 | Ghafir | 34 | 32 | ۗ ۚ |
| 40:82 | Ghafir | 26 | 25 | ۚ |
| 40:85 | Ghafir | 19 | 17 | ۖ ۖ |
| 41:6 | Fussilat | 17 | 16 | ۗ |
| 41:9 | Fussilat | 16 | 14 | ۞ ۚ |
| 41:12 | Fussilat | 21 | 19 | ۚ ۚ |
| 41:14 | Fussilat | 24 | 23 | ۖ |
| 41:15 | Fussilat | 27 | 25 | ۖ ۖ |
| 41:16 | Fussilat | 21 | 19 | ۖ ۖ |
| 41:21 | Fussilat | 19 | 18 | ۖ |
| 41:24 | Fussilat | 12 | 11 | ۖ |
| 41:25 | Fussilat | 27 | 25 | ۞ ۖ |
| 41:28 | Fussilat | 16 | 14 | ۖ ۖ |
| 41:31 | Fussilat | 17 | 16 | ۖ |
| 41:34 | Fussilat | 18 | 17 | ۚ |
| 41:36 | Fussilat | 12 | 11 | ۖ |
| 41:37 | Fussilat | 20 | 19 | ۚ |
| 41:38 | Fussilat | 13 | 12 | ۩ |
| 41:39 | Fussilat | 24 | 22 | ۚ ۚ |
| 41:40 | Fussilat | 29 | 26 | ۗ ۚ ۖ |
| 41:41 | Fussilat | 10 | 9 | ۖ |
| 41:42 | Fussilat | 14 | 13 | ۖ |
| 41:43 | Fussilat | 18 | 17 | ۚ |
| 41:44 | Fussilat | 34 | 30 | ۖ ۗ ۖ ۚ |
| 41:45 | Fussilat | 20 | 18 | ۗ ۚ |
| 41:46 | Fussilat | 13 | 11 | ۖ ۗ |
| 41:47 | Fussilat | 31 | 28 | ۞ ۚ ۚ |
| 41:48 | Fussilat | 13 | 12 | ۖ |
| 41:50 | Fussilat | 33 | 32 | ۚ |
| 41:53 | Fussilat | 20 | 19 | ۗ |
| 41:54 | Fussilat | 13 | 12 | ۗ |
| 42:4 | Ash-Shura | 11 | 10 | ۖ |
| 42:5 | Ash-Shura | 21 | 19 | ۚ ۗ |
| 42:7 | Ash-Shura | 23 | 22 | ۚ |
| 42:8 | Ash-Shura | 20 | 19 | ۚ |
| 42:9 | Ash-Shura | 17 | 16 | ۖ |
| 42:10 | Ash-Shura | 16 | 15 | ۚ |
| 42:11 | Ash-Shura | 23 | 19 | ۚ ۖ ۚ ۖ |
| 42:12 | Ash-Shura | 15 | 13 | ۖ ۚ |
| 42:13 | Ash-Shura | 42 | 38 | ۞ ۖ ۚ ۚ |
| 42:14 | Ash-Shura | 32 | 30 | ۚ ۚ |
| 42:15 | Ash-Shura | 43 | 34 | ۖ ۖ ۖ ۖ ۖ ۖ ۖ ۖ ۖ |
| 42:17 | Ash-Shura | 12 | 11 | ۗ |
| 42:18 | Ash-Shura | 24 | 22 | ۖ ۗ |
| 42:19 | Ash-Shura | 10 | 9 | ۖ |
| 42:20 | Ash-Shura | 23 | 22 | ۖ |
| 42:21 | Ash-Shura | 24 | 22 | ۚ ۗ |
| 42:22 | Ash-Shura | 27 | 24 | ۗ ۖ ۚ |
| 42:23 | Ash-Shura | 32 | 29 | ۗ ۗ ۚ |
| 42:24 | Ash-Shura | 25 | 22 | ۖ ۗ ۚ |
| 42:26 | Ash-Shura | 13 | 12 | ۚ |
| 42:27 | Ash-Shura | 19 | 17 | ۞ ۚ |
| 42:28 | Ash-Shura | 14 | 13 | ۚ |
| 42:29 | Ash-Shura | 17 | 16 | ۚ |
| 42:31 | Ash-Shura | 15 | 14 | ۖ |
| 42:33 | Ash-Shura | 16 | 15 | ۚ |
| 42:36 | Ash-Shura | 18 | 17 | ۖ |
| 42:40 | Ash-Shura | 16 | 14 | ۖ ۚ |
| 42:42 | Ash-Shura | 16 | 15 | ۚ |
| 42:44 | Ash-Shura | 21 | 20 | ۗ |
| 42:45 | Ash-Shura | 29 | 27 | ۗ ۗ |
| 42:46 | Ash-Shura | 17 | 16 | ۗ |
| 42:47 | Ash-Shura | 22 | 21 | ۚ |
| 42:48 | Ash-Shura | 30 | 27 | ۖ ۗ ۖ |
| 42:49 | Ash-Shura | 17 | 15 | ۚ ۚ |
| 42:50 | Ash-Shura | 13 | 11 | ۖ ۚ |
| 42:51 | Ash-Shura | 24 | 22 | ۞ ۚ |
| 42:52 | Ash-Shura | 29 | 27 | ۚ ۚ |
| 42:53 | Ash-Shura | 16 | 15 | ۗ |
| 43:11 | Az-Zukhruf | 13 | 12 | ۚ |
| 43:15 | Az-Zukhruf | 10 | 9 | ۚ |
| 43:19 | Az-Zukhruf | 14 | 12 | ۚ ۚ |
| 43:20 | Az-Zukhruf | 17 | 15 | ۗ ۖ |
| 43:24 | Az-Zukhruf | 16 | 14 | ۞ ۖ |
| 43:25 | Az-Zukhruf | 8 | 7 | ۖ |
| 43:32 | Az-Zukhruf | 28 | 25 | ۚ ۚ ۗ |
| 43:35 | Az-Zukhruf | 14 | 12 | ۚ ۚ |
| 43:43 | Az-Zukhruf | 9 | 8 | ۖ |
| 43:44 | Az-Zukhruf | 7 | 6 | ۖ |
| 43:48 | Az-Zukhruf | 14 | 13 | ۖ |
| 43:51 | Az-Zukhruf | 18 | 17 | ۖ |
| 43:54 | Az-Zukhruf | 8 | 7 | ۚ |
| 43:57 | Az-Zukhruf | 10 | 9 | ۞ |
| 43:58 | Az-Zukhruf | 16 | 14 | ۚ ۚ |
| 43:61 | Az-Zukhruf | 11 | 10 | ۚ |
| 43:62 | Az-Zukhruf | 8 | 7 | ۖ |
| 43:63 | Az-Zukhruf | 18 | 17 | ۖ |
| 43:64 | Az-Zukhruf | 10 | 9 | ۚ |
| 43:65 | Az-Zukhruf | 12 | 11 | ۖ |
| 43:71 | Az-Zukhruf | 17 | 15 | ۖ ۖ |
| 43:77 | Az-Zukhruf | 9 | 8 | ۖ |
| 43:80 | Az-Zukhruf | 12 | 11 | ۚ |
| 43:84 | Az-Zukhruf | 12 | 11 | ۚ |
| 43:87 | Az-Zukhruf | 9 | 8 | ۖ |
| 43:89 | Az-Zukhruf | 7 | 6 | ۚ |
| 44:3 | Ad-Dukhaan | 9 | 8 | ۚ |
| 44:5 | Ad-Dukhaan | 7 | 6 | ۚ |
| 44:6 | Ad-Dukhaan | 8 | 7 | ۚ |
| 44:7 | Ad-Dukhaan | 9 | 8 | ۖ |
| 44:8 | Ad-Dukhaan | 11 | 10 | ۖ |
| 44:11 | Ad-Dukhaan | 6 | 5 | ۖ |
| 44:15 | Ad-Dukhaan | 7 | 6 | ۚ |
| 44:17 | Ad-Dukhaan | 9 | 8 | ۞ |
| 44:18 | Ad-Dukhaan | 10 | 9 | ۖ |
| 44:19 | Ad-Dukhaan | 10 | 9 | ۖ |
| 44:24 | Ad-Dukhaan | 7 | 6 | ۖ |
| 44:28 | Ad-Dukhaan | 5 | 4 | ۖ |
| 44:31 | Ad-Dukhaan | 8 | 7 | ۚ |
| 44:37 | Ad-Dukhaan | 14 | 12 | ۚ ۖ |
| 44:42 | Ad-Dukhaan | 9 | 8 | ۚ |
| 44:56 | Ad-Dukhaan | 11 | 10 | ۖ |
| 44:57 | Ad-Dukhaan | 8 | 7 | ۚ |
| 45:6 | Al-Jaathiya | 13 | 12 | ۖ |
| 45:8 | Al-Jaathiya | 15 | 14 | ۖ |
| 45:9 | Al-Jaathiya | 12 | 11 | ۚ |
| 45:10 | Al-Jaathiya | 21 | 19 | ۖ ۖ |
| 45:11 | Al-Jaathiya | 12 | 11 | ۖ |
| 45:12 | Al-Jaathiya | 15 | 14 | ۞ |
| 45:13 | Al-Jaathiya | 17 | 16 | ۚ |
| 45:15 | Al-Jaathiya | 13 | 11 | ۖ ۖ |
| 45:17 | Al-Jaathiya | 26 | 24 | ۖ ۚ |
| 45:19 | Al-Jaathiya | 17 | 15 | ۚ ۖ |
| 45:21 | Al-Jaathiya | 18 | 17 | ۚ |
| 45:23 | Al-Jaathiya | 25 | 24 | ۚ |
| 45:24 | Al-Jaathiya | 23 | 21 | ۚ ۖ |
| 45:27 | Al-Jaathiya | 11 | 10 | ۚ |
| 45:28 | Al-Jaathiya | 15 | 14 | ۚ |
| 45:29 | Al-Jaathiya | 12 | 11 | ۚ |
| 45:30 | Al-Jaathiya | 14 | 13 | ۚ |
| 45:35 | Al-Jaathiya | 17 | 16 | ۚ |
| 45:37 | Al-Jaathiya | 9 | 8 | ۖ |
| 46:3 | Al-Ahqaf | 16 | 15 | ۚ |
| 46:4 | Al-Ahqaf | 30 | 29 | ۖ |
| 46:8 | Al-Ahqaf | 29 | 25 | ۖ ۖ ۖ ۖ |
| 46:9 | Al-Ahqaf | 25 | 24 | ۖ |
| 46:10 | Al-Ahqaf | 25 | 24 | ۖ |
| 46:11 | Al-Ahqaf | 20 | 19 | ۚ |
| 46:12 | Al-Ahqaf | 17 | 16 | ۚ |
| 46:15 | Al-Ahqaf | 49 | 45 | ۖ ۖ ۚ ۖ |
| 46:16 | Al-Ahqaf | 19 | 18 | ۖ |
| 46:18 | Al-Ahqaf | 18 | 17 | ۖ |
| 46:19 | Al-Ahqaf | 10 | 9 | ۖ |
| 46:21 | Al-Ahqaf | 26 | 25 | ۞ |
| 46:24 | Al-Ahqaf | 20 | 18 | ۚ ۖ |
| 46:25 | Al-Ahqaf | 15 | 14 | ۚ |
| 46:28 | Al-Ahqaf | 19 | 17 | ۖ ۚ |
| 46:29 | Al-Ahqaf | 19 | 18 | ۖ |
| 46:32 | Al-Ahqaf | 19 | 18 | ۚ |
| 46:33 | Al-Ahqaf | 23 | 22 | ۚ |
| 46:34 | Al-Ahqaf | 20 | 18 | ۖ ۚ |
| 46:35 | Al-Ahqaf | 30 | 27 | ۚ ۚ ۚ |
| 47:2 | Muhammad | 19 | 18 | ۙ |
| 47:3 | Muhammad | 19 | 18 | ۚ |
| 47:4 | Muhammad | 40 | 38 | ۚ ۗ |
| 47:10 | Muhammad | 19 | 16 | ۞ ۚ ۖ |
| 47:12 | Muhammad | 23 | 22 | ۖ |
| 47:15 | Muhammad | 47 | 44 | ۖ ۖ ۖ |
| 47:16 | Muhammad | 25 | 24 | ۚ |
| 47:18 | Muhammad | 17 | 15 | ۖ ۚ |
| 47:19 | Muhammad | 15 | 14 | ۗ |
| 47:20 | Muhammad | 30 | 27 | ۖ ۙ ۖ |
| 47:21 | Muhammad | 13 | 12 | ۚ |
| 47:25 | Muhammad | 17 | 16 | ۙ |
| 47:26 | Muhammad | 16 | 15 | ۖ |
| 47:30 | Muhammad | 14 | 12 | ۚ ۚ |
| 47:33 | Muhammad | 11 | 10 | ۞ |
| 47:36 | Muhammad | 14 | 13 | ۚ |
| 47:38 | Muhammad | 32 | 29 | ۖ ۚ ۚ |
| 48:4 | Al-Fath | 21 | 19 | ۗ ۚ |
| 48:5 | Al-Fath | 20 | 19 | ۚ |
| 48:6 | Al-Fath | 24 | 21 | ۚ ۖ ۖ |
| 48:7 | Al-Fath | 9 | 8 | ۚ |
| 48:10 | Al-Fath | 27 | 25 | ۚ ۖ |
| 48:11 | Al-Fath | 40 | 37 | ۚ ۚ ۚ |
| 48:14 | Al-Fath | 16 | 14 | ۚ ۚ |
| 48:15 | Al-Fath | 35 | 31 | ۖ ۚ ۖ ۚ |
| 48:16 | Al-Fath | 30 | 28 | ۖ ۖ |
| 48:17 | Al-Fath | 29 | 27 | ۗ ۖ |
| 48:18 | Al-Fath | 20 | 19 | ۞ |
| 48:19 | Al-Fath | 8 | 7 | ۗ |
| 48:21 | Al-Fath | 15 | 14 | ۚ |
| 48:23 | Al-Fath | 13 | 12 | ۖ |
| 48:24 | Al-Fath | 20 | 19 | ۚ |
| 48:25 | Al-Fath | 43 | 40 | ۚ ۖ ۚ |
| 48:26 | Al-Fath | 29 | 28 | ۚ |
| 48:27 | Al-Fath | 30 | 28 | ۖ ۖ |
| 48:28 | Al-Fath | 15 | 14 | ۚ |
| 48:29 | Al-Fath | 60 | 54 | ۚ ۖ ۖ ۚ ۚ ۗ |
| 49:1 | Al-Hujuraat | 17 | 15 | ۖ ۚ |
| 49:3 | Al-Hujuraat | 18 | 17 | ۚ |
| 49:5 | Al-Hujuraat | 13 | 12 | ۚ |
| 49:7 | Al-Hujuraat | 30 | 28 | ۚ ۚ |
| 49:8 | Al-Hujuraat | 8 | 7 | ۚ |
| 49:9 | Al-Hujuraat | 33 | 30 | ۖ ۚ ۖ |
| 49:10 | Al-Hujuraat | 11 | 10 | ۚ |
| 49:11 | Al-Hujuraat | 42 | 39 | ۖ ۖ ۚ |
| 49:12 | Al-Hujuraat | 35 | 31 | ۖ ۚ ۚ ۚ |
| 49:13 | Al-Hujuraat | 22 | 20 | ۚ ۚ |
| 49:14 | Al-Hujuraat | 31 | 27 | ۞ ۖ ۖ ۚ |
| 49:15 | Al-Hujuraat | 19 | 18 | ۚ |
| 49:16 | Al-Hujuraat | 17 | 16 | ۚ |
| 49:17 | Al-Hujuraat | 21 | 19 | ۖ ۖ |
| 49:18 | Al-Hujuraat | 11 | 10 | ۚ |
| 50:1 | Qaaf | 4 | 3 | ۚ |
| 50:3 | Qaaf | 8 | 7 | ۖ |
| 50:4 | Qaaf | 10 | 9 | ۖ |
| 50:11 | Qaaf | 10 | 8 | ۖ ۚ |
| 50:14 | Qaaf | 10 | 9 | ۚ |
| 50:15 | Qaaf | 11 | 10 | ۚ |
| 50:16 | Qaaf | 15 | 14 | ۖ |
| 50:19 | Qaaf | 10 | 9 | ۖ |
| 50:20 | Qaaf | 7 | 6 | ۚ |
| 50:27 | Qaaf | 11 | 10 | ۞ |
| 50:34 | Qaaf | 6 | 5 | ۖ |
| 50:42 | Qaaf | 8 | 7 | ۚ |
| 50:44 | Qaaf | 10 | 9 | ۚ |
| 50:45 | Qaaf | 15 | 13 | ۖ ۖ |
| 51:16 | Adh-Dhaariyat | 10 | 9 | ۚ |
| 51:21 | Adh-Dhaariyat | 5 | 4 | ۚ |
| 51:25 | Adh-Dhaariyat | 10 | 9 | ۖ |
| 51:28 | Adh-Dhaariyat | 11 | 9 | ۖ ۖ |
| 51:30 | Adh-Dhaariyat | 9 | 8 | ۖ |
| 51:31 | Adh-Dhaariyat | 6 | 5 | ۞ |
| 51:46 | Adh-Dhaariyat | 9 | 8 | ۖ |
| 51:50 | Adh-Dhaariyat | 9 | 8 | ۖ |
| 51:51 | Adh-Dhaariyat | 12 | 11 | ۖ |
| 51:53 | Adh-Dhaariyat | 7 | 6 | ۚ |
| 52:16 | At-Tur | 13 | 12 | ۖ |
| 52:20 | At-Tur | 8 | 7 | ۖ |
| 52:21 | At-Tur | 20 | 19 | ۚ |
| 52:24 | At-Tur | 8 | 7 | ۞ |
| 52:28 | At-Tur | 10 | 9 | ۖ |
| 52:32 | At-Tur | 9 | 8 | ۚ |
| 52:33 | At-Tur | 7 | 6 | ۚ |
| 52:36 | At-Tur | 8 | 7 | ۚ |
| 52:38 | At-Tur | 10 | 9 | ۖ |
| 52:42 | At-Tur | 8 | 7 | ۖ |
| 52:43 | At-Tur | 10 | 9 | ۚ |
| 52:48 | At-Tur | 11 | 10 | ۖ |
| 53:23 | An-Najm | 27 | 25 | ۚ ۖ |
| 53:26 | An-Najm | 19 | 18 | ۞ |
| 53:28 | An-Najm | 18 | 16 | ۖ ۖ |
| 53:30 | An-Najm | 17 | 16 | ۚ |
| 53:32 | An-Najm | 35 | 31 | ۚ ۚ ۖ ۖ |
| 53:52 | An-Najm | 10 | 9 | ۖ |
| 53:62 | An-Najm | 4 | 3 | ۩ |
| 54:3 | Al-Qamar | 7 | 6 | ۚ |
| 54:5 | Al-Qamar | 6 | 5 | ۖ |
| 54:6 | Al-Qamar | 9 | 8 | ۘ |
| 54:8 | Al-Qamar | 9 | 8 | ۖ |
| 54:9 | Al-Qamar | 10 | 9 | ۞ |
| 54:28 | Al-Qamar | 9 | 8 | ۖ |
| 54:34 | Al-Qamar | 10 | 9 | ۖ |
| 54:35 | Al-Qamar | 8 | 7 | ۚ |
| 55:29 | Ar-Rahmaan | 11 | 10 | ۚ |
| 55:33 | Ar-Rahmaan | 17 | 16 | ۚ |
| 55:54 | Ar-Rahmaan | 10 | 9 | ۚ |
| 56:75 | Al-Waaqia | 5 | 4 | ۞ |
| 57:1 | Al-Hadid | 10 | 9 | ۖ |
| 57:2 | Al-Hadid | 13 | 11 | ۖ ۖ |
| 57:3 | Al-Hadid | 10 | 9 | ۖ |
| 57:4 | Al-Hadid | 39 | 36 | ۚ ۖ ۚ |
| 57:5 | Al-Hadid | 9 | 8 | ۚ |
| 57:6 | Al-Hadid | 13 | 12 | ۚ |
| 57:7 | Al-Hadid | 16 | 15 | ۖ |
| 57:8 | Al-Hadid | 16 | 15 | ۙ |
| 57:9 | Al-Hadid | 18 | 17 | ۚ |
| 57:10 | Al-Hadid | 41 | 37 | ۚ ۚ ۚ ۚ |
| 57:12 | Al-Hadid | 23 | 22 | ۚ |
| 57:14 | Al-Hadid | 21 | 20 | ۖ |
| 57:15 | Al-Hadid | 18 | 15 | ۚ ۖ ۖ |
| 57:16 | Al-Hadid | 30 | 28 | ۞ ۖ |
| 57:17 | Al-Hadid | 14 | 13 | ۚ |
| 57:19 | Al-Hadid | 22 | 20 | ۖ ۖ |
| 57:20 | Al-Hadid | 42 | 39 | ۖ ۖ ۚ |
| 57:21 | Al-Hadid | 27 | 25 | ۚ ۚ |
| 57:22 | Al-Hadid | 22 | 21 | ۚ |
| 57:23 | Al-Hadid | 16 | 15 | ۗ |
| 57:24 | Al-Hadid | 13 | 12 | ۗ |
| 57:25 | Al-Hadid | 30 | 28 | ۖ ۚ |
| 57:26 | Al-Hadid | 16 | 14 | ۖ ۖ |
| 57:27 | Al-Hadid | 41 | 39 | ۖ ۖ |
| 57:28 | Al-Hadid | 22 | 21 | ۚ |
| 57:29 | Al-Hadid | 24 | 22 | ۙ ۚ |
| 58:1 | Al-Mujaadila | 19 | 18 | ۚ |
| 58:2 | Al-Mujaadila | 26 | 23 | ۖ ۚ ۚ |
| 58:3 | Al-Mujaadila | 23 | 21 | ۚ ۚ |
| 58:4 | Al-Mujaadila | 30 | 26 | ۖ ۚ ۚ ۗ |
| 58:5 | Al-Mujaadila | 20 | 18 | ۚ ۚ |
| 58:6 | Al-Mujaadila | 17 | 15 | ۚ ۚ |
| 58:7 | Al-Mujaadila | 50 | 47 | ۖ ۖ ۚ |
| 58:8 | Al-Mujaadila | 40 | 38 | ۚ ۖ |
| 58:9 | Al-Mujaadila | 20 | 19 | ۖ |
| 58:10 | Al-Mujaadila | 18 | 17 | ۚ |
| 58:11 | Al-Mujaadila | 32 | 30 | ۖ ۚ |
| 58:12 | Al-Mujaadila | 24 | 22 | ۚ ۚ |
| 58:13 | Al-Mujaadila | 26 | 24 | ۚ ۚ |
| 58:14 | Al-Mujaadila | 20 | 19 | ۞ |
| 58:15 | Al-Mujaadila | 11 | 10 | ۖ |
| 58:17 | Al-Mujaadila | 17 | 15 | ۚ ۖ |
| 58:18 | Al-Mujaadila | 19 | 17 | ۖ ۚ |
| 58:19 | Al-Mujaadila | 17 | 15 | ۚ ۚ |
| 58:21 | Al-Mujaadila | 10 | 9 | ۚ |
| 58:22 | Al-Mujaadila | 56 | 51 | ۚ ۖ ۚ ۚ ۚ |
| 59:1 | Al-Hashr | 12 | 11 | ۖ |
| 59:2 | Al-Hashr | 44 | 40 | ۚ ۖ ۖ ۚ |
| 59:3 | Al-Hashr | 15 | 14 | ۖ |
| 59:4 | Al-Hashr | 13 | 12 | ۖ |
| 59:6 | Al-Hashr | 26 | 25 | ۚ |
| 59:7 | Al-Hashr | 40 | 37 | ۚ ۚ ۖ |
| 59:8 | Al-Hashr | 19 | 18 | ۚ |
| 59:9 | Al-Hashr | 32 | 31 | ۚ |
| 59:11 | Al-Hashr | 29 | 28 | ۞ |
| 59:13 | Al-Hashr | 13 | 12 | ۚ |
| 59:14 | Al-Hashr | 26 | 23 | ۚ ۚ ۚ |
| 59:15 | Al-Hashr | 12 | 11 | ۖ |
| 59:17 | Al-Hashr | 11 | 10 | ۚ |
| 59:18 | Al-Hashr | 19 | 17 | ۖ ۚ |
| 59:19 | Al-Hashr | 11 | 10 | ۚ |
| 59:20 | Al-Hashr | 11 | 10 | ۚ |
| 59:21 | Al-Hashr | 19 | 18 | ۚ |
| 59:22 | Al-Hashr | 15 | 13 | ۖ ۖ |
| 59:23 | Al-Hashr | 20 | 19 | ۚ |
| 59:24 | Al-Hashr | 20 | 17 | ۖ ۚ ۖ |
| 60:1 | Al-Mumtahana | 51 | 48 | ۙ ۚ ۚ |
| 60:3 | Al-Mumtahana | 15 | 13 | ۚ ۚ |
| 60:4 | Al-Mumtahana | 53 | 52 | ۖ |
| 60:5 | Al-Mumtahana | 14 | 13 | ۖ |
| 60:6 | Al-Mumtahana | 20 | 19 | ۚ |
| 60:7 | Al-Mumtahana | 18 | 15 | ۞ ۚ ۚ |
| 60:8 | Al-Mumtahana | 22 | 21 | ۚ |
| 60:9 | Al-Mumtahana | 22 | 21 | ۚ |
| 60:10 | Al-Mumtahana | 64 | 55 | ۖ ۖ ۖ ۖ ۚ ۚ ۚ ۖ ۚ |
| 60:11 | Al-Mumtahana | 22 | 21 | ۚ |
| 60:12 | Al-Mumtahana | 40 | 38 | ۙ ۖ |
| 61:1 | As-Saff | 12 | 11 | ۖ |
| 61:5 | As-Saff | 25 | 23 | ۖ ۚ |
| 61:6 | As-Saff | 32 | 31 | ۖ |
| 61:7 | As-Saff | 17 | 16 | ۚ |
| 61:11 | As-Saff | 16 | 15 | ۚ |
| 61:12 | As-Saff | 18 | 17 | ۚ |
| 61:13 | As-Saff | 11 | 9 | ۖ ۗ |
| 61:14 | As-Saff | 38 | 35 | ۖ ۖ ۖ |
| 62:3 | Al-Jumu'a | 9 | 8 | ۚ |
| 62:4 | Al-Jumu'a | 11 | 10 | ۚ |
| 62:5 | Al-Jumu'a | 25 | 23 | ۚ ۚ |
| 62:7 | Al-Jumu'a | 10 | 9 | ۚ |
| 62:8 | Al-Jumu'a | 19 | 18 | ۖ |
| 62:9 | Al-Jumu'a | 22 | 21 | ۚ |
| 62:11 | Al-Jumu'a | 23 | 21 | ۚ ۚ |
| 63:1 | Al-Munaafiqoon | 18 | 17 | ۗ |
| 63:2 | Al-Munaafiqoon | 13 | 12 | ۚ |
| 63:4 | Al-Munaafiqoon | 29 | 22 | ۞ ۖ ۖ ۖ ۚ ۚ ۖ |
| 63:6 | Al-Munaafiqoon | 19 | 18 | ۚ |
| 63:7 | Al-Munaafiqoon | 21 | 20 | ۗ |
| 63:8 | Al-Munaafiqoon | 18 | 17 | ۚ |
| 63:9 | Al-Munaafiqoon | 18 | 17 | ۚ |
| 63:11 | Al-Munaafiqoon | 12 | 11 | ۚ |
| 64:1 | At-Taghaabun | 19 | 17 | ۖ ۖ |
| 64:2 | At-Taghaabun | 12 | 11 | ۚ |
| 64:3 | At-Taghaabun | 10 | 9 | ۖ |
| 64:4 | At-Taghaabun | 15 | 14 | ۚ |
| 64:6 | At-Taghaabun | 18 | 16 | ۚ ۚ |
| 64:7 | At-Taghaabun | 20 | 18 | ۚ ۚ |
| 64:8 | At-Taghaabun | 11 | 10 | ۚ |
| 64:9 | At-Taghaabun | 30 | 27 | ۖ ۗ ۚ |
| 64:10 | At-Taghaabun | 12 | 11 | ۖ |
| 64:11 | At-Taghaabun | 18 | 16 | ۗ ۚ |
| 64:12 | At-Taghaabun | 12 | 11 | ۚ |
| 64:13 | At-Taghaabun | 10 | 9 | ۚ |
| 64:14 | At-Taghaabun | 19 | 18 | ۚ |
| 64:15 | At-Taghaabun | 9 | 8 | ۚ |
| 64:16 | At-Taghaabun | 17 | 16 | ۗ |
| 64:17 | At-Taghaabun | 13 | 12 | ۚ |
| 65:1 | At-Talaaq | 46 | 41 | ۖ ۖ ۚ ۚ ۚ |
| 65:2 | At-Talaaq | 32 | 30 | ۚ ۚ |
| 65:3 | At-Talaaq | 24 | 21 | ۚ ۚ ۚ |
| 65:4 | At-Talaaq | 30 | 28 | ۚ ۚ |
| 65:5 | At-Talaaq | 15 | 14 | ۚ |
| 65:6 | At-Talaaq | 36 | 32 | ۚ ۚ ۖ ۖ |
| 65:7 | At-Talaaq | 28 | 25 | ۖ ۚ ۚ |
| 65:10 | At-Talaaq | 18 | 16 | ۖ ۚ |
| 65:11 | At-Talaaq | 36 | 34 | ۚ ۖ |
| 66:1 | At-Tahrim | 16 | 14 | ۖ ۚ |
| 66:2 | At-Tahrim | 13 | 11 | ۚ ۖ |
| 66:3 | At-Tahrim | 31 | 29 | ۖ ۖ |
| 66:4 | At-Tahrim | 23 | 21 | ۖ ۖ |
| 66:7 | At-Tahrim | 12 | 11 | ۖ |
| 66:8 | At-Tahrim | 47 | 45 | ۖ ۖ |
| 66:9 | At-Tahrim | 13 | 11 | ۚ ۖ |
| 66:10 | At-Tahrim | 28 | 27 | ۖ |
| 67:2 | Al-Mulk | 12 | 11 | ۚ |
| 67:3 | Al-Mulk | 20 | 18 | ۖ ۖ |
| 67:5 | Al-Mulk | 13 | 12 | ۖ |
| 67:6 | Al-Mulk | 8 | 7 | ۖ |
| 67:8 | Al-Mulk | 14 | 13 | ۖ |
| 67:13 | Al-Mulk | 10 | 9 | ۖ |
| 67:15 | Al-Mulk | 15 | 14 | ۖ |
| 67:17 | Al-Mulk | 13 | 12 | ۖ |
| 67:19 | Al-Mulk | 17 | 15 | ۚ ۚ |
| 67:20 | Al-Mulk | 16 | 15 | ۚ |
| 67:21 | Al-Mulk | 13 | 12 | ۚ |
| 67:23 | Al-Mulk | 13 | 12 | ۖ |
| 67:29 | Al-Mulk | 14 | 13 | ۖ |
| 68:1 | Al-Qalam | 5 | 4 | ۚ |
| 68:33 | Al-Qalam | 10 | 8 | ۖ ۚ |
| 68:39 | Al-Qalam | 13 | 12 | ۙ |
| 68:43 | Al-Qalam | 12 | 11 | ۖ |
| 68:44 | Al-Qalam | 11 | 10 | ۖ |
| 68:45 | Al-Qalam | 6 | 5 | ۚ |
| 69:17 | Al-Haaqqa | 10 | 9 | ۚ |
| 69:28 | Al-Haaqqa | 5 | 4 | ۜ |
| 69:41 | Al-Haaqqa | 8 | 7 | ۚ |
| 69:42 | Al-Haaqqa | 7 | 6 | ۚ |
| 70:11 | Al-Ma'aarij | 10 | 9 | ۚ |
| 70:15 | Al-Ma'aarij | 4 | 3 | ۖ |
| 70:19 | Al-Ma'aarij | 5 | 4 | ۞ |
| 70:39 | Al-Ma'aarij | 6 | 5 | ۖ |
| 70:44 | Al-Ma'aarij | 10 | 9 | ۚ |
| 71:4 | Nooh | 20 | 18 | ۚ ۖ |
| 71:24 | Nooh | 9 | 8 | ۖ |
| 72:2 | Al-Jinn | 10 | 9 | ۖ |
| 72:9 | Al-Jinn | 14 | 13 | ۖ |
| 72:11 | Al-Jinn | 10 | 9 | ۖ |
| 72:13 | Al-Jinn | 15 | 14 | ۖ |
| 72:14 | Al-Jinn | 11 | 10 | ۖ |
| 72:17 | Al-Jinn | 11 | 10 | ۚ |
| 72:23 | Al-Jinn | 17 | 16 | ۚ |
| 73:18 | Al-Muzzammil | 7 | 6 | ۚ |
| 73:19 | Al-Muzzammil | 10 | 9 | ۖ |
| 73:20 | Al-Muzzammil | 90 | 78 | ۞ ۚ ۚ ۖ ۚ ۙ ۙ ۖ ۚ ۚ ۚ ۖ |
| 74:16 | Al-Muddaththir | 6 | 5 | ۖ |
| 74:31 | Al-Muddaththir | 63 | 57 | ۙ ۙ ۙ ۚ ۚ ۚ |
| 74:53 | Al-Muddaththir | 6 | 5 | ۖ |
| 74:56 | Al-Muddaththir | 12 | 11 | ۚ |
| 75:27 | Al-Qiyaama | 4 | 3 | ۜ |
| 76:13 | Al-Insaan | 11 | 10 | ۖ |
| 76:19 | Al-Insaan | 10 | 9 | ۞ |
| 76:21 | Al-Insaan | 14 | 13 | ۖ |
| 76:28 | Al-Insaan | 10 | 9 | ۖ |
| 76:29 | Al-Insaan | 10 | 9 | ۖ |
| 76:30 | Al-Insaan | 12 | 11 | ۚ |
| 76:31 | Al-Insaan | 11 | 10 | ۚ |
| 77:38 | Al-Mursalaat | 6 | 5 | ۖ |
| 78:37 | An-Naba | 11 | 10 | ۖ |
| 78:38 | An-Naba | 15 | 14 | ۖ |
| 78:39 | An-Naba | 10 | 9 | ۖ |
| 79:27 | An-Naazi'aat | 7 | 6 | ۚ |
| 82:19 | Al-Infitaar | 10 | 9 | ۖ |
| 83:14 | Al-Mutaffifin | 10 | 8 | ۖ ۜ |
| 83:26 | Al-Mutaffifin | 7 | 6 | ۚ |
| 84:21 | Al-Inshiqaaq | 7 | 6 | ۩ |
| 85:9 | Al-Burooj | 11 | 10 | ۚ |
| 85:11 | Al-Burooj | 15 | 14 | ۚ |
| 87:7 | Al-A'laa | 10 | 9 | ۚ |
| 89:17 | Al-Fajr | 6 | 5 | ۖ |
| 89:23 | Al-Fajr | 10 | 9 | ۚ |
| 96:19 | Al-Alaq | 6 | 5 | ۩ |
| 98:5 | Al-Bayyina | 17 | 16 | ۚ |
| 98:6 | Al-Bayyina | 17 | 16 | ۚ |
| 98:8 | Al-Bayyina | 23 | 21 | ۖ ۚ |
| 100:9 | Al-Aadiyaat | 8 | 7 | ۞ |
| 104:4 | Al-Humaza | 5 | 4 | ۖ |
| 110:3 | An-Nasr | 8 | 7 | ۚ |
