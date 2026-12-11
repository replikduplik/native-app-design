# native-app-design

Claude için uygulama arayüzü tasarım skill'i. SwiftUI, Flutter, Jetpack Compose, React Native ve Tauri/Electron ile yazılan uygulamalarda Claude'un **göz alıcı, akışkan ve kaliteli** arayüz tasarlamasını sağlar. Ayrıca sonucu ekran görüntüsü ve kare kare animasyon olarak yakalayıp kontrol etmesine yarayan scriptler içerir.

Claude'un hazır `frontend-design` skill'i web sayfalarına göre yazılmış. Bu skill, web sayfası olmayan uygulamalar için onun yerine kullanılır.

*English summary at the bottom.*

![Butona basma animasyonunun kare kare görüntüsü](docs/press-demo.png)
<sub>Skill'in yakalama scriptleriyle alınmış bir buton animasyonu: basınca küçülme, bırakınca yaylanarak geri gelme.</sub>

---

## Ne yapar?

- **Önce tasarım planı:** renk paleti (açık ve koyu), yazı tipleri, köşe ve derinlik kuralları, animasyon ayarları ve ekran taslakları. Kodlamadan önce bu plan "her uygulamada görülen sıradan tasarım mı?" diye kontrol edilir.
- **Akışkan butonlar:** her butonun tüm durumları tasarlanır. Basınca anında küçülür, bırakınca hafifçe zıplar. Yüklenirken spinner'a, bitince tik işaretine dönüşür, hata olunca sallanır. Telefonda titreşim verir.
- **Hareket sistemi:** dört hazır yay (spring) ayarı: `snappy`, `smooth`, `bouncy`, `gentle`. Animasyonlar parmağı takip eder ve yarıda kesilebilir. Butonlar menüye, ikonlar arama kutusuna dönüşebilir.
- **İmza öğe:** her uygulamada akılda kalacak tek bir şey seçilir, gerisi sakin tutulur.
- **Platforma uygunluk:** Mac'te sidebar, toolbar ve klavye kısayolları, telefonda başparmakla erişim gibi sistem davranışları korunur.
- **Yapay zekâ tasarımı tuzakları:** gradient başlık kartları, renkli daire içinde ikonlar, her yerde zıplayan animasyonlar gibi kalıplardan kaçınılır.
- **Türkçe desteği:** İ/ı büyük harf sorunu, ₺, tarih ve sayı biçimleri.
- **Görsel kontrol:** ekran görüntüsü, video kaydı ve animasyonu tek görselde kare kare gösteren ızgara.

## Kurulum

### A) Claude uygulaması (web, masaüstü, mobil)

1. Bu repodaki **[`dist/native-app-design.zip`](dist/native-app-design.zip)** dosyasını indir (dosyaya tıkla, sağ üstteki indirme düğmesine bas).
2. Claude'da **Customize > Skills** sayfasını aç.
3. **+** düğmesine, ardından **Upload a skill** seçeneğine bas.
4. İndirdiğin ZIP'i seç. Skill listende görünecek; açık olduğundan emin ol.

> ZIP'i açmana gerek yok, olduğu gibi yükle.
> Ayarlar menüsünde **Code execution and file creation** açık olmalı.

### B) Claude Code (terminal)

Tüm projelerinde kullanmak için:

```bash
git clone https://github.com/replikduplik/native-app-design.git /tmp/nad
mkdir -p ~/.claude/skills
cp -r /tmp/nad/native-app-design ~/.claude/skills/
```

Sadece bir projede kullanmak (ve ekipteki herkesin otomatik alması) için, projenin kökünde:

```bash
git clone https://github.com/replikduplik/native-app-design.git /tmp/nad
mkdir -p .claude/skills
cp -r /tmp/nad/native-app-design .claude/skills/
git add .claude/skills/native-app-design && git commit -m "Add native-app-design skill"
```

Windows (PowerShell) için hedef klasör: `$HOME\.claude\skills\`.

## Kullanım

Skill kendiliğinden devreye girer. Arayüz tasarımı isteyen bir şey yazman yeterli:

- "SwiftUI ile Mac için müşteri takip (CRM) uygulamasının ana ekranını tasarla."
- "Flutter uygulamamdaki 'Kaydet' butonunu akışkan yap: basınca küçülsün, yüklenirken spinner'a dönüşsün."
- "Bu Tauri uygulamasının ayarlar ekranı çok sıradan, daha karakterli hale getir."
- "Önce HTML prototip yap, animasyonu kare kare göster, sonra Compose'a geçelim."

Claude önce kısa bir tasarım planı sunar. Onaylayınca kodlar ve mümkünse sonucu görüntüleyip kendisi kontrol eder.

## Görsel kontrol (isteğe bağlı)

Claude'un sonucu kendi gözüyle kontrol edebilmesi için scriptler `native-app-design/scripts/` klasöründe:

| Script / şablon | Ne için | Gereken |
|---|---|---|
| `scripts/web_capture.py` | HTML prototip, Tauri/Electron, React Native Web, Flutter web: ekran görüntüsü + etkileşim kaydı | Python 3, `pip install playwright pillow`, Chrome (veya `playwright install chromium`) |
| `scripts/contact_sheet.py` | Videoyu veya kareleri tek ızgara görsele çevirir | Python 3, Pillow, ffmpeg |
| `scripts/mac_capture.sh` | SwiftUI/AppKit/UIKit: simülatörde veya Mac'te çalıştırma, ekran görüntüsü, video | macOS, Xcode; Ekran Kaydı ve Erişilebilirlik izni |
| `references/SwiftUISnapshots.swift` | SwiftUI bileşenlerini açık/koyu, büyük yazı boyutunda PNG'ye çevirir | Xcode test hedefi |
| `references/flutter_design_capture_test.dart` | Flutter bileşen görüntüleri + basma animasyonu kare kare | Flutter SDK |

Örnek:

```bash
python3 native-app-design/scripts/web_capture.py --url http://localhost:5173 --out cap \
  --viewport 390x844 --video \
  --steps "wait:400; shot:rest; down:#save; wait:150; shot:pressed; up; wait:800; shot:done"

python3 native-app-design/scripts/contact_sheet.py --video cap/session.webm \
  --fps 30 --start 0.8 --duration 1.0 --out press.png
```

**Bilinmesi gerekenler**

- SwiftUI yalnızca macOS'ta çalışır. Claude'un web sürümü Linux ortamında çalıştığı için SwiftUI'ı orada görüntüleyemez. Çözüm: Claude masaüstü uygulamasından proje klasörünü bağlamak (Claude komutları senin Mac'inde çalıştırır) ya da bir ekran kaydı yüklemek.
- `mac_capture.sh` sadece macOS'ta çalışır. Windows/Linux kullananlar için web ve Flutter yakalama araçları yine çalışır.
- Mac scripti ve Swift/Flutter şablonları ilk sürümde gerçek projelerde henüz denenmedi; sorun görürsen issue aç.

## Güncelleme ve katkı

Skill'i değiştirdiysen yüklenecek ZIP'i yeniden oluştur:

```bash
./package.sh
```

Claude uygulamasında güncellemek için yeni ZIP'i aynı yoldan tekrar yükle. Öneri ve düzeltmeler için issue veya pull request açabilirsin.

## Klasör yapısı

```
native-app-design/          # skill'in kendisi (Claude bunu okur)
  SKILL.md                  # tasarım kuralları ve süreç
  scripts/                  # yakalama scriptleri
  references/               # SwiftUI ve Flutter test şablonları
dist/native-app-design.zip  # Claude'a yüklenecek paket
docs/                       # README görselleri
package.sh                  # ZIP'i yeniden oluşturur
```

---

## English summary

A Claude skill for designing distinctive, fluid, high-quality app UIs in SwiftUI, Flutter, Jetpack Compose, React Native and Tauri/Electron. It plans a design system before coding (palette, type, depth, spring presets, signature element), designs every button state (press, spring release, loading, success, error), avoids common AI-generated UI patterns, and ships scripts that capture screenshots and turn interaction recordings into frame-by-frame contact sheets so the result can actually be reviewed.

**Install:** Claude app → download [`dist/native-app-design.zip`](dist/native-app-design.zip), then Customize > Skills > + > Upload a skill. Claude Code → copy the `native-app-design/` folder into `~/.claude/skills/` or your project's `.claude/skills/`.

## License

MIT
