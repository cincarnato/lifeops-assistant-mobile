
#Build APK
flutter build apk --release

#Send to phone
adb  -s 3A161FDJG00243 install -r build/app/outputs/flutter-apk/app-release.apk

