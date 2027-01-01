# RiseDisplay — Erosion edition (experimental)

<img src="Branding/RiseDisplay.xcassets/RiseDisplay.appiconset/RiseDisplay.png" alt="RiseDisplay" width="120" />

هذه النسخة تعتمد على مشروع [Erosion](https://github.com/jailbreakdotparty/Erosion) المثبت عند e7cc5347ce0fd1f5592213a76f6fac150226b1d0. المصدر الأصلي يجلب وقت البناء، والتعديل الفعلي موجود في patches. لا تستند النسخة الجديدة إلى تطبيق معاينة الصور السابق؛ ذلك محفوظ في فرع ios-preview.

- يظهر خيار Resolution في وضع iPadOS على iPhone 15 Pro (iPhone16,1) بنظام iOS 27.0.1.
- **إثبات التطبيق**: بعد Apply يُعاد قراءة plist من القرص ولا يُعلَن النجاح إلا بعد التحقق (`verifyApplied`).
- **شاشة Diagnostics** للقراءة فقط (من داخل شاشة Resolution): حاوية app group، carrier bookmark، قابلية الكتابة، وتحليل نسبة العرض/الحواف — تكشف سبب 513 و«no carrier bookmark».
- **صفّ الملاءمة الحيّ**: يتنبأ بنسبة الحواف قبل الـ respring؛ الحواف نتيجة نسبة عرض لا خلل.
- تبقى حدود الدقة الأصلية (مع إظهار سبب الرفض)، وزر Revert أصبح آمنًا ومتحقَّقًا.
- لا تعديل لملفات الألعاب أو لآليات الأمان/الاستغلال أو الصلاحيات في المصدر الأصلي، ولا تطوير استغلال جديد.
- الاسم والأيقونة من RiseDisplay، ومعرف الحزمة الأصلي لم يتغير.
- GitHub Actions يبني IPA غير موقعة فقط. البناء لا يثبت التشغيل على جهاز حقيقي ولا إزالة الحواف السوداء (تحتاج جهازًا + اللعبة).

السبب الجذري الكامل وخطة الحل في [`docs/تحليل-RiseDisplay.md`](docs/تحليل-RiseDisplay.md). باختصار: أعطال 513 و«no carrier bookmark» و4097 سببها **توقيع** لا يطابق الحزمة (`bundleMatchesCertificate=false`) فتنهار سلسلة blobswap؛ والحواف السوداء مسألة نسبة عرض (4:3 من تخطيط iPad على لوحة 19.5:9). رياضيات الحواف مُختبَرة في [`tests/fit_model.py`](tests/fit_model.py).

تعديل المصدر مرخص وفق ترخيص Erosion الأصلي (LICENSE). حقوق المشروع الأصلي ومساهميه محفوظة.
