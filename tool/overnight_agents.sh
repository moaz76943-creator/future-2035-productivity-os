#!/data/data/com.termux/files/usr/bin/bash
set -u

cd ~/future-2035-productivity-os || exit 1
LOG_FILE="packs/auto_batches/overnight.log"
DONE_FILE="packs/auto_batches/done_batches.txt"
touch "$DONE_FILE"

command -v termux-wake-lock >/dev/null 2>&1 && termux-wake-lock || true
trap 'command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true' EXIT

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

if ! command -v claude >/dev/null 2>&1; then
  log "❌ أداة claude غير موجودة في PATH. تأكد من تثبيتها في Termux."
  exit 1
fi

# طابور الدفعات الكامل: إصلاح اللغات أولاً ثم التوسع من المستوى 1 إلى المستوى 4
BATCHES=(
  "01_de_audit_gender|مراجعة وتصحيح جميع الأسماء الألمانية (de) وتوثيق der/die/das بدقة في packs/auto_batches/tier1_de_fixed.csv بدون تكرار"
  "02_tier1_greetings_food|توسيع المستوى 1 (basics.greetings, basics.courtesy, home.food_and_drink) بـ 120 صفاً عالي الجودة للغات de,en,es,fr,it,pt-BR,nl,ar في packs/auto_batches/tier1_batch_02.csv"
  "03_tier1_questions_health|توسيع المستوى 1 (basics.questions, basics.numbers_and_time, health.body_and_wellbeing, home.appliances) بـ 120 صفاً في packs/auto_batches/tier1_batch_03.csv"
  "04_tier2_home_clothing|توسيع المستوى 2 (home.colors, home.rooms_and_furniture, home.clothing) بـ 120 صفاً في packs/auto_batches/tier2_batch_01.csv"
  "05_tier2_shopping_transport|توسيع المستوى 2 (life.shopping_and_money, life.transport_and_directions) بـ 120 صفاً في packs/auto_batches/tier2_batch_02.csv"
  "06_tier2_family_weather|توسيع المستوى 2 (life.family_and_people, life.weather_and_nature) بـ 120 صفاً في packs/auto_batches/tier2_batch_03.csv"
  "07_tier3_study_work|توسيع المستوى 3 (study.core_verbs, study.school_and_learning, work.office_and_professions) بـ 120 صفاً في packs/auto_batches/tier3_batch_01.csv"
  "08_tier3_travel_emotions|توسيع المستوى 3 (travel.hotel_and_airport, life.emotions_and_traits) بـ 120 صفاً في packs/auto_batches/tier3_batch_02.csv"
  "09_tier4_world_tech|توسيع المستوى 4 (world.countries_and_places, work.technology_and_tools) بـ 100 صف في packs/auto_batches/tier4_batch_01.csv"
  "10_tier4_hobbies_academic|توسيع المستوى 4 (life.hobbies_and_sports, study.abstract_and_academic) بـ 100 صف في packs/auto_batches/tier4_batch_02.csv"
)

log "🚀 بدء التشغيل الليلي للوكلاء (${#BATCHES[@]} دفعات مجدولة)"

for item in "${BATCHES[@]}"; do
  BATCH_ID="${item%%|*}"
  TASK_DESC="${item#*|}"

  if grep -qx "$BATCH_ID" "$DONE_FILE"; then
    log "⏭️ تخطي الدفعة المكتملة مسبقاً: $BATCH_ID"
    continue
  fi

  log "▶️ بدء الدفعة: $BATCH_ID"
  PROMPT="اقرأ packs/AGENT_EXPANSION_GUIDE.md و packs/LANGUAGE_RULES.md و packs/language_rules.json أولاً.
المهمة المطلوبة الآن ($BATCH_ID): $TASK_DESC.
شروط صارمة:
1. تنسيق CSV بالأعمدة: tier,topic,lang,term,gender_article,pos,translation
2. للألمانية (de): كل اسم (pos=noun) يجب أن يحتوي gender_article دقيق (der أو die أو das) والاسم يبدأ بحرف كبير.
3. يُمنع تماماً تكرار كلمات موجودة في packs/auto_batches/*.csv.
4. يُمنع إضافة أي نطق صوتي مكتوب تحت الترجمة.
5. يُمنع استخدام اللغات he أو iw أو syr.
6. لا تعدّل أي ملفات Dart أو Android.
بعد الإنشاء شغّل: python3 tool/validate_batch.py وتأكد من نجاحه."

  # مهلة 15 دقيقة لكل دفعة حتى لا يتجمد السكريبت طوال الليل
  if timeout 900 claude -p "$PROMPT" --dangerously-skip-permissions >> "$LOG_FILE" 2>&1; then
    if python3 tool/validate_batch.py >> "$LOG_FILE" 2>&1; then
      git add packs/auto_batches/
      if ! git diff --cached --quiet; then
        git commit -m "feat(packs): overnight batch $BATCH_ID" >> "$LOG_FILE" 2>&1
        git push origin claude-dev >> "$LOG_FILE" 2>&1 || log "⚠️ فشل push مؤقتاً في $BATCH_ID (سيُرفع مع الدفعة التالية)"
      fi
      echo "$BATCH_ID" >> "$DONE_FILE"
      log "✅ نجحت الدفعة وحُفظت: $BATCH_ID"
    else
      log "❌ فشل الفحص للدفعة $BATCH_ID — التراجع عن التعديلات غير الصالحة"
      git checkout -- packs/auto_batches/ 2>/dev/null || true
      git clean -fd -e overnight.log -e done_batches.txt packs/auto_batches/ 2>/dev/null || true
    fi
  else
    log "⚠️ انتهت المهلة أو تعثرت أداة claude في الدفعة $BATCH_ID — التنظيف والانتقال للتالية"
    git checkout -- packs/auto_batches/ 2>/dev/null || true
  fi

  # استراحة 60 ثانية بين الدفعات لتجنب حدود الاستخدام (Rate Limits)
  log "⏳ استراحة 60 ثانية قبل الدفعة التالية..."
  sleep 60
done

log "🏁 اكتمل التشغيل الليلي بالكامل!"
