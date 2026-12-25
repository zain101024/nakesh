# نقش: ويدجز عربية للآيفون

تطبيق SwiftUI وWidgetKit، يحتاج iOS 17 أو أحدث.

## استخراج ملف IPA من GitHub
1. أنشئ مستودعًا جديدًا وارفع محتويات هذا المجلد كما هي، ومعها المجلد المخفي `.github`.
2. افتح تبويب **Actions** وانتظر انتهاء **Build IPA**.
3. نزّل `Naqsh.ipa` من صفحة **Releases**.
4. وقّعه وثبّته ببرنامج التوقيع. لا بد أن يوقّع إضافة الويدجز `NaqshWidgets.appex` مع التطبيق ولا يحذفها.

## لو معك ماك
`brew install xcodegen && xcodegen generate && open Naqsh.xcodeproj`

## المزامنة بين التطبيق والويدجز
تعتمد على App Group. لو أداة التوقيع لا تدعمها، اختر الثيم والمدينة من «تعديل الويدجت» مباشرة.

## الخطوط
Amiri وAref Ruqaa وReem Kufi برخصة SIL OFL، ونصوص الرخص في مجلد `Fonts`.
