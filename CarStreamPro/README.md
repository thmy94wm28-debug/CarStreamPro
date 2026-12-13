# CarStreamPro — iOS Media Hub, Screen Recorder & CarPlay Audio Companion

**CarStreamPro** është një projekt i strukturuar profesionalisht në **Swift / SwiftUI** për iOS (iOS 16+) që kombinon:
1. **Media Hub (YouTube, Twitch, TikTok)**: Shfletues i dedikuar me `WKWebView` që mbështet luajtjen inline, Picture-in-Picture (PiP), dhe audio në sfond.
2. **Screen Recorder (ReplayKit)**: Regjistrim i ekranit brenda aplikacionit (`RPScreenRecorder`) dhe regjistrim i plotë i sistemit (`RPBroadcastSampleHandler` Broadcast Upload Extension) me ruajtje në galeri (`Photos`) ose në bibliotekën lokale të aplikacionit.
3. **Apple CarPlay (`CarPlaySceneDelegate`)**: Integrim me `CPTemplateApplicationSceneDelegate` (`CPTabBarTemplate`, `CPListTemplate`, `CPNowPlayingTemplate`).

---

## Gjenerimi automatik i `.ipa` nga Windows (me GitHub Actions)

Meqë jeni në Windows dhe nuk keni Mac/Xcode, projekti përfshin `project.yml` dhe `.github/workflows/build-ipa.yml`:
1. Krijoni një repository të ri në **GitHub** dhe ngarkoni të gjithë skedarët e këtij projekti (përfshirë dosjen `.github`).
2. Shkoni te skeda **Actions** në GitHub dhe nisni workflow-n **Build iOS IPA** (ose bëni një push).
3. Pas ~2 minutash, shkarkoni skedarin **CarStreamPro.ipa** nga seksioni *Artifacts* në fund të faqes së build-it.
4. Instaloni **Sideloadly** ose **AltStore** në Windows, lidhni iPhone-in me USB, dhe hidhni `CarStreamPro.ipa` te Sideloadly me Apple ID-në tuaj.
