# মসজিদ হিসাব — Flutter Android starter

## এই প্রাথমিক সংস্করণে আছে
- বাংলা ড্যাশবোর্ড
- নগদ আয় ও ব্যয়ের এন্ট্রি
- সভাপতি-অনুমোদনের অপেক্ষায় থাকা লেনদেন
- অনুমোদন/বাতিলের ডেমো ব্যবস্থা
- অনুমোদিত লেনদেন থেকে নগদ ব্যালেন্স
- সদস্যের ভূমিকা ও রিপোর্টের প্রাথমিক স্ক্রিন

## গুরুত্বপূর্ণ সীমাবদ্ধতা
এটি UI ও workflow prototype। বর্তমানে ডেটা অ্যাপ চালু থাকা অবস্থায় মেমোরিতে থাকে; অ্যাপ বন্ধ করলে ডেমো ডেটা reset হবে।
এখনো Firebase login, cloud database, প্রকৃত multi-user sync, role security, PDF/Excel export, backup এবং release APK যুক্ত করা হয়নি।
বাস্তব মসজিদের আর্থিক হিসাব ব্যবহারের আগে এসব যুক্ত ও পরীক্ষা করা আবশ্যক।

## চালানোর নিয়ম
1. Flutter SDK এবং Android Studio ইনস্টল করুন।
2. টার্মিনালে এই ফোল্ডারে যান।
3. `flutter pub get`
4. `flutter run`

## APK বানানো
Firebase ও নিরাপত্তা সংযোগ সম্পন্ন করে পরীক্ষা করার পর:
`flutter build apk --release`

## বাস্তব ব্যবহারের আগে প্রয়োজন
- Firebase project ও Android app registration
- Authentication (প্রতিটি সদস্যের আলাদা অ্যাকাউন্ট)
- Firestore database এবং নিরাপত্তা rules
- অনুমোদন লগ ও transaction audit trail
- নিয়মিত backup ও restore পরীক্ষা
- সভাপতি/কোষাধ্যক্ষের অনুমতি পরীক্ষা
