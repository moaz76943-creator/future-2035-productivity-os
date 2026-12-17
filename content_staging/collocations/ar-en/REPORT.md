# تقرير collocations ar/en — C0251–C0600 (muse-agent4)

الحالة: **منجز بانتظار فحص أمل المستقل واعتماد مخطط v1** — لا اعتماد ذاتي.

## الأعداد الفعلية
- 350 تركيبًا C0251–C0600 بلا نقص/تكرار، 5 أجزاء مصدر × 70.
- الموضوعات: work 35، education 35، health/body 35، travel/transport 35،
  home 35، technology 35، environment/weather 35، money/shopping 35،
  communication/social 35، emotions/character/time 35.
- register: neutral 337 / formal 10 / informal 3.
- المستويات: A1 56 / A2 154 / B1 135 / B2 5.
- كل سجل: مقابل عربي، مثال كامل EN/AR، بديل موثق بملاحظة استعمال،
  proprietary_safe=true، native_reviewed=false.
- مستبعدات بالفلتر من الدفعة النهائية: 0؛ مرشحات ما قبل التأليف UNKNOWN.

## البناء وQA (تشغيل فعلي)
- `BUILT collocations_C0251-C0600.json: 350 collocations` وإعادة البناء
  حتمية (البصمة نفسها قبل/بعد).
- `QA PASSED: 0 errors` — اختبار سلبي بجذور حرفية PASS، صفر إصابات على
  كلمات بريئة ملتبسة PASS. الفحوص: أعداد/معرّفات/فرادة تراكيب، U+FFFD،
  «حضرتك»، تنوين الفتح على الألف، فلتر محظورات AR/EN، تسرب أبجدية،
  بديل لكل سجل، مثال يستخدم رأس التركيب (مع تصريفات شاذة).
- Dual-Pass: مراجع مستقل راجع 350 وأبلغ 21 ملاحظة مؤكدة أُصلحت في
  المصدر وأعيد البناء (ERRORS.md E-001..E-004).

## حدود UNKNOWN
مخطط أمل الأصلي غير مرئي في claude-dev فالمخطط v1 مقترح؛ روابط المفردات
UNKNOWN (وسوم فقط)؛ لا مراجعة ناطق أصلي؛ الشيوع حكم تحريري بلا corpus.
QA يثبت الشكل والفلتر والأعداد لا الصحة الدلالية الكاملة.

## بصمات SHA-256
- collocations_C0251-C0600.json (212,442 بايت): `72b5769ab520c86f94731c88dd883ef1b0a564e10971a58fdb8ed240cb743c08`
- build_collocations.py: `3c8233398abbcb07767a3b6d5c40910d6ecd09e0b2ea6aa84bbe61baace44d8f`
- qa_collocations.py: `a8bb81d0a81f01dc4a84d33f7a24b05e0d5886cfec0d4c6e83cc68cc5820987b`
- SCHEMA.md: `d4ead798ea18fccb2a487a72a2f855fbfd04d78fa01d03d812a1319533689a51`
- PRIVACY-CARD.md: `15debc84b590823fbadc689869672612e3fbc6112706136dc6416e680dc1abf9`
- ERRORS.md: `93734e58467298a1b8c7c9ac69274f96544442713ef9681fd55a2bd54ec8f0e0`
- source_parts/part1_C0251-C0320.json: `e2cdc0c037ce986a3b91e3b397400f5354bea0c1a96a866a7d91df800e50b911`
- source_parts/part2_C0321-C0390.json: `6cdfab62019362e27444106e2aabe4bf3200853ea06796b0fc2aa03045142e7b`
- source_parts/part3_C0391-C0460.json: `697b45fe471d3b689eb8c23995f8a3a8c2b5ba3c4b385aa3d4bd0275df05a0bb`
- source_parts/part4_C0461-C0530.json: `c4addff009334dc0cfeccbda0f57000d287a96c7961243f167455be132ce16d7`
- source_parts/part5_C0531-C0600.json: `f917763b8a0ff6784bba30c37c983318733d6bd2350b5a0e2278ed561ce3bce8`
