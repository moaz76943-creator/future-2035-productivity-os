# Store listing — draft (claims limited to implemented features)

Corrected 2026-12-31 against claude-dev ecc011fa and the current
AndroidManifest. Removed from the older draft on purpose: "20 languages"
(the registry `lib/l10n/languages.json` holds 81 languages/dialects),
distraction guard / AccessibilityService (absent from the current
manifest), and the pure-black clock (conflicts with the light-only rule).
Nothing here is submitted; category, audience, price, countries, developer
name and contact email are the owner's decisions in Play Console.
Ordered pre-upload gates and owner-only steps: `CLOSED_TEST_GATES.md`.

**App name:** Deep Focus (10 characters; Play title limit 30)

**Category (owner decision):** Productivity recommended (tasks, focus,
calendar, notes are the core); Education is the alternative (81-language
learning is large). Only one category can be chosen; tags (max 5) are
picked from Play Console's own list at setup time.

**Short description (en, 70/80 chars):** Tasks, focus timer, calendar, notes and flashcards in one private app.

**Short description (ar, 67/80 chars):** المهام والتركيز والتقويم والملاحظات والبطاقات في تطبيق واحد خاص بك.

**Full description (en):**
Deep Focus brings planning, focus and language learning together on your
device, without an account.

• Tasks with projects, subtasks, priorities, due dates, reminders and repeats
• Focus timer linked to the task you are working on, with breaks
• Calendar with day, week, month and agenda views, recurring events
• Notes with Markdown, checklists, tags and notebooks
• Goals and habits with streaks, and insights from your own records only
• Flashcards with spaced repetition (Again / Hard / Good / Easy), read-aloud,
  optional voice recordings for your own cards, and export to PDF/Anki
• Language learning in 81 languages and dialects: words, sentences, verb
  conjugation, graded stories, conversation practice, listening and dictation
• Handwriting practice for scripts, in every supported language
• Nature sound mixer that keeps playing with the screen off
• Encrypted on-device storage, no account, password-encrypted backups you export
• One banner ad (Google AdMob, with Google's consent form where required)
• Optional AI summaries only if you enable them with your own provider and
  consent before any note text is sent

**Full description (ar):**
يجمع Deep Focus التخطيط والتركيز وتعلّم اللغات على جهازك، دون حساب.

• مهام بمشاريع ومهام فرعية وأولويات ومواعيد وتذكيرات وتكرار
• مؤقّت تركيز مرتبط بالمهمة التي تعمل عليها، مع فواصل
• تقويم بعروض اليوم والأسبوع والشهر والأجندة وأحداث متكررة
• ملاحظات بـMarkdown وقوائم تحقق ووسوم ودفاتر
• أهداف وعادات بسلاسل استمرارية، ورؤى من سجلاتك وحدها
• بطاقات بتكرار متباعد وقراءة صوتية وتسجيل صوتي اختياري لبطاقاتك،
  وتصدير إلى PDF وAnki
• تعلّم لغات في 81 لغة ولهجة: كلمات وجمل وتصريف أفعال وقصص متدرجة
  ومحادثة واستماع وإملاء
• تدريب كتابة يدوية للحروف في كل لغة مدعومة
• خلاط أصوات طبيعة يستمر والشاشة مطفأة
• تخزين مشفّر على الجهاز، دون حساب، ونسخ احتياطية مشفّرة بكلمة سر تصدّرها بنفسك
• إعلان بانر واحد (Google AdMob، مع نموذج موافقة Google حيث يلزم)
• ملخصات ذكاء اصطناعي اختيارية فقط إن فعّلتها بمزوّدك الخاص ووافقت قبل إرسال أي نص

Other listing languages are not drafted. Do not machine-translate the
listing without review; naturalness is unknown without native speakers.
A closed test can start with the en/ar listings above.

**Graphics** (regenerate/check with `python3 tool/store_assets.py generate|check`):

- [x] Store icon `docs/store/icon_512.png` — 512×512 PNG, 262,995 bytes
  (Play limit 1024 KB), exported from `assets/branding/app_icon.png`.
  Alt text: "Deep Focus icon: blue ring with a play triangle and green leaves"
- [x] Feature graphic `docs/store/feature_graphic.png` — 1024×500 PNG, no
  alpha, light background, app icon, app name, the short description above
  and the current en home screenshot. No people, no invented claims.
  Alt text: "Deep Focus icon and home screen with today's focus and tasks"
- [x] Phone screenshots `docs/store/screenshots/{en,ar}/` — 8 + 8 at
  1080×1920, no alpha, rendered from the real current screens with sample
  content entered through the app's own repositories. Regenerate via the
  DF screens workflow dispatch (`store_screenshots=true`), which runs
  `STORE_SCREENSHOTS=1 flutter test test/store/store_screenshots_test.dart`
  and commits the result to the dispatched branch. Before submission,
  compare against a device capture; no mock-ups.
  Alt texts: Home / Tasks / Calendar / Project / Focus timer / Habits /
  Flashcards / Insights, per file name.
- [ ] Tablet/large-screen screenshots: none. Optional; recommended 4+ if
  tablets are targeted (owner decision).
- [ ] Preview video: optional, none prepared. If added later: YouTube URL,
  ads off, public/unlisted, no music (project rule).

**Play Console declarations — draft answers (confirm at submission):**

- Contains ads: **Yes** (AdMob banner; UMP consent where required).
- App access: no account, no sign-in, no restricted login for reviewers.
- Target audience: owner decision. Draft recommendation for a closed
  test: 18+ only, not directed at children. Selecting children triggers
  the Families policy and ads restrictions.
- Content rating: answer the questionnaire truthfully in Console (no
  violence/sex/gambling/drugs in app content, contains ads, user-created
  content stays on device, optional user-configured AI endpoint). The
  resulting rating is unknown until the questionnaire is completed.
- Data safety: see `docs/store/DATA_SAFETY.md`. Final answers must be
  re-derived from the merged AAB manifest.
- Privacy policy URL: **missing** — hosting and contact are the owner's.
  Required in Console and inside the app even though the developer
  collects nothing. The app currently shows a privacy statement in
  Settings but no hosted URL.
- Health apps declaration: draft "My app doesn't provide any health
  features" (habits/insights are the user's own records; no health data
  access) — confirm at submission.
- Financial features: draft "none" (no payments, no in-app purchases) —
  confirm at submission.
- Government apps: no. News app: no.
- Foreground service (mediaPlayback): declaration plus a video showing
  the user starting nature sounds, playback continuing with the screen
  off, and pause/stop from the notification. The sounds are nature
  recordings and generated noise only (`lib/features/sounds/domain/nature_sound.dart`),
  no music. Draft impact text: "If deferred or interrupted, the
  user-started focus sounds stop, breaking the focus session the user
  explicitly started; playback is user-initiated and stoppable anytime."
- AccessibilityService declaration: not applicable to the current
  manifest. Only if a guard returns: prominent in-app disclosure,
  affirmative consent, Console declaration, demo video.
- Exact alarm: `SCHEDULE_EXACT_ALARM` is declared only up to API 32; no
  `USE_EXACT_ALARM`. Confirm no declaration is requested for the AAB.
- Price: free (draft; owner decision). Countries: owner decision.
  Developer name and public contact email: owner decision.
- Release notes (closed test, en): "First closed test build. Please test
  tasks, focus timer, calendar, notes, flashcards and language learning,
  and report anything confusing or broken."
  (ar): «أول نسخة اختبار مغلق. يرجى تجربة المهام والتركيز والتقويم
  والملاحظات والبطاقات وتعلّم اللغات، والإبلاغ عن أي التباس أو عطل.»
