# Jan Nivesh (UI only, Android)

## Get the APK from GitHub
1. Create a new empty GitHub repo.
2. In this folder: `git init && git add . && git commit -m "UI" && git branch -M main && git remote add origin <repo-url> && git push -u origin main`
3. Open the repo's **Actions** tab, open the "Build APK" run, and download **jan-nivesh-apk**.

## Or build on your PC (Flutter installed)
    flutter create --platforms=android --org com.jannivesh --project-name jan_nivesh .
    flutter run
    flutter build apk --release

All numbers and news are sample data. The artwork in `assets/` is cropped from the client's mockups.
The release APK is debug-signed (Flutter default): fine for demos, not for Play Store.
