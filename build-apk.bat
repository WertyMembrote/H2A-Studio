@echo off
if exist gradlew.bat (
  call gradlew.bat assembleDebug
) else (
  call gradle assembleDebug
)
if %errorlevel% neq 0 exit /b %errorlevel%
copy /Y app\build\outputs\apk\debug\app-debug.apk "h2a-studio-v1.0.0-signed.apk"
echo SUCCESS! Installable APK created: h2a-studio-v1.0.0-signed.apk
