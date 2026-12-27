<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Hop uygulama simgesi – dört çizgili yıldız işareti">

# Hop

**2.6.3**

- Pano: genişletilen liste her zaman yeniden daraltılabilir.
- Monitör: Apple Silicon'da işlemci sıcaklığı, soğutma penceresindeki gibi çekirdek sensörlerinden gelir; grafik biriminin kendi değeri var.
- Monitör: disk satırı kullanılan alan yerine boş alanı gösterebilir.

**2.6.2**

- İlk açılış sihirbazı: “Atla”, açık olan her şeyi gösteren tek bir özet ekranına götürür; yeni kısayol adımında genel bir anahtar var, böylece panel tuşu kapatılabilir.
- Ayarlar → Otomasyon bir yapay zekâ ajanını (Claude Code, Codex, Cursor, VS Code ve diğer programlar) bağlar: Hop hazır komutu ya da ayar bloğunu gösterir, ardından ajan zamanlayıcı kurabilir, görev ekleyebilir ve takipçiyi açabilir. Bir MCP sunucusu olan hopctl mcp ile çalışır.
- Takipçi: geçmişi CSV veya JSON olarak dışa aktarın.
- Ayarlarda ve el kitabında arama var, bir de komut paleti.
- Küçük düzeltmeler: raftaki adlar simgelerinin altına sığar, ajan köprüsü işlemciyi daha az yorar.

**2.6.1**

- Başka bir uygulama uykuya yeniden izin verse bile kapak modu Mac'i uyanık tutar.
- Monitör, kaç CPU çekirdeğinin meşgul olduğunu gösterir, örneğin 8/10.
- Zamanlayıcı: bittiğinde bildirimden 5 dakika ekleyin. Takipçi aktif günlerden oluşan serinizi gösterir.
- Shift-tık pano kaydını açar, raf dosya ve klasörleri de alır, gizlenen modül eski yerine döner. Ekran görüntülerinde bulanıklık ayarları çubuğu her zaman ekranda kalır.

**2.6.0**

- Yeni prompter modülü: yayın ya da sunum sırasında ekranın üstünde okunacak metni gösterir.
- Kapak kapalı modu ve soğutma hataları düzeltildi.
- Kaldırıcı App Store uygulamalarını da siliyor: Tam Disk Erişimi yerine yönetici parolasını soruyor.
- Diğer küçük hatalar düzeltildi.

**2.5.10**

- Kapak ne kadar uzun süre kapalı kalmış olursa olsun, yeniden açtığınızda kapak modu açık kalır.

**2.5.9**

- Kapak modu siz kapatana, süresi dolana ya da Mac uyuyana veya kapanana kadar açık kalır.
- Torrent kaldırma menüsü tek satıra sığar. Soğutma bildirimi yalnızca elle seçilen fan modu bittikten sonra görünür.

**2.5.8**

- Yanında Hop'un bir test sürümü kurulu olsa bile yapay zekâ ajanlarının komutları her zaman Hop'a ulaşır.

**2.5.7**

- Kapak kapalı ve ekran kararmışken Awake ve kapak düğmesi artık yaklaşık bir buçuk dakika sonra kapanmaz. Bir güvenlik önlemi kapak düğmesini kapatırsa Awake çalışmaya devam eder.

**2.5.6**

- Ses mikserini başlatmak ve Hop Mix’i durdurmak artık Hop’u durdurmaz. Mikser tıklar tıklamaz başladığını gösterir.

**2.5.5**

- Denetimler tıklar tıklamaz yanıt verir: kapak kapalı düğmesi, soğutma modları, VPN, ağ filtresi, klavye kilidi, oturum açılışında başlatma ve hız testini durdurma. Reddedilen değişiklik nedeniyle birlikte geri döner.
- Uygulama kaldırma, Çöp Sepeti’ni boşaltma, güncelleme kurma ve pencere yerleştirme artık Hop’u durdurmaz.

**2.5.3**

- Kişisel eklentiler: ayarlardan kendi dosyalarını içe aktar. Her eklenti başlangıçta kapalıdır ve çalışmadan önce erişim ister.
- Soğutma modu seçildiğinde uygulanır; monitör doğrulanan modu gösterir. Fansız Mac’lerde bu durum açıkça belirtilir.
- Kapak düğmesi ile Awake zamanlayıcısı birbirinden bağımsız çalışır.
- Metin veya görsel önizlemesi için pano öğesinin üzerine gel. Pano kısayolu varsayılan olarak kapalıdır.

[SDK](../plugins/sdk-v1.md) · [kendi eklentini oluştur](../plugins/authoring.md)

**macOS menü çubuğu için minik bir yol arkadaşı: zamanlayıcı, zaman takibi,
yapılacaklar, uyku engelleme, sistem monitörü, pano geçmişi, dosya
dönüştürücü, pencere yöneticisi, hafif bir torrent istemcisi, ekran
görüntüleri, ekranın üzerine çizme, metin tanıma ve daha fazlası.
İhtiyacınız olanları açar, simgedeki en fazla dört sekmeye dağıtırsınız.
Tek tık – ihtiyacınız olan her şey elinizin altında.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop'un resmî Homebrew kataloğuna girmesi için 225 yıldız gerekiyor ve her yıldız onu bu hedefe biraz daha yaklaştırıyor.

📣 Hop'u [Instagram](https://www.instagram.com/hop.tools/) ve [X](https://x.com/hoptools) üzerinden takip edin.

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · **Türkçe** · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/tr/overview.webp" width="360" alt="Hop paneli – nokta matrisli ekran, hazır ayarlar ve çalışma-mola döngüleriyle menü çubuğu zamanlayıcısı">

</div>

Hop, Mac'inizin menü çubuğunda yaşar ve bir avuç küçük aracın yerini
alır: Pomodoro tarzı bir zamanlayıcı, yapılacaklar listeli bir zaman
takibi, caffeinate benzeri bir uyku engelleyici, sistem monitörü, pano
yöneticisi, sürükle-bırak dosya dönüştürücü, pencere yerleştirici, bir uygulama güvenlik duvarı ve hafif bir torrent istemcisi – tek bir hafif, yerel uygulama; kullandığınız
modüller simgedeki en fazla dört sekmeye dağılmış.


## İndir

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – açın ve `Hop.app`'i Uygulamalar klasörüne sürükleyin (önerilen)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – aynı uygulamanın düz arşiv hâli (yerleşik güncelleyici bunu kullanır); bkz. [en son sürüm](https://github.com/antonyshakirov/hop/releases/latest)
- Hızlı yansı: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop bir Apple Developer ID ile imzalanmış ve Apple tarafından
noterlenmiştir, bu yüzden macOS onu diğer uygulamalar gibi açar. Kaynak kodu
herkese açıktır ve yerleşik güncellemeler Ed25519 ile doğrulanır. macOS 14
veya üzeri gerekir.

### 2.4.6

### 2.4.5

- menü çubuğu: disk alanı, bellek, pil ve diğer verileri seçin
- ayarlar: modüller işlevlerine göre gruplandı
- panel: yükseklik her sekmeye uyarlanır

### 2.4.4

- Zaman takibi: kayıtlı sürelerin klavyeyle düzenlenmesi düzeltildi.
- Zaman alanları yalnızca rakam ve iki nokta kabul eder. Yer tutucu ve girilen değer aynı hizada gösterilir.

### 2.4.3

- Torrent: seçilmeyen dosyalar artık oluşturulmuyor veya değiştirilmiyor.
- Zaman takibi: oturum süresi değiştiğinde kesin başlangıç zamanı korunur.

### 2.4.1

- Menü çubuğu simgesine tekrar tıklamak paneli gizler.
- Sayı alanları, ayarlar arasında geçiş yaparken girilen değeri korur.
- Tek sekme varsa ayarlar ve çıkış satırı gizlenir. Her iki işlem de simgenin sağ tık menüsünde bulunur.

### 2.3.2

- Sistem izleme: bellek ve grafik yükü menü çubuğundaki sorun uyarısını yakar, grafik yükünün kendi eşikleri var.
- Uyuma: oturum ve kapak kapalı çalışma güncellemeden sonra geri gelir.

### 2.3.1

- Iki ekranla, içeriği ekrandan uzun olduğunda panel menü çubuğunda kalır.

### 2.3.0

- Hop, tam silinmemiş uygulamaların kalıntılarını bulup temizler.
- macOS 27: uyumluluk iyileştirildi.
- Pano: sağ tıklayarak bir kaydı dosya olarak kaydedebilirsiniz.
- Torrentler: bir torrentin tek dosyası kaldırılabilir, satıra sağ tıklamak menü açar.
- Trafik engelleme: pencerede filtre anahtarı.
- Diğer hata düzeltmeleri ve iyileştirmeler.

### 2.2.1

- “Trafik engelleme” modülü, filtre yeniden başladığında artık bildirim göstermiyor.

### 2.2.0

- Yeni modül “trafik engelleme”: hangi programların internete çıktığını ve nereye gittiğini gör, tek tıkla bir programın tamamını ya da yalnızca bir adresini engelle.
- Hop, macOS 27'ye uyarlandı.
- Metin tanıma: güncellemeden sonraki ilk okuma da hemen olur, sonuç penceresinin açılıp açılmayacağını bir ayar belirler.
- Hız testi erken durdurulabilir.

### 2.1.8

- hata düzeltmeleri

## Özellikler

### Alanlar

Simge en fazla dört sekme tutar ve her modülü istediğiniz sekmeye
sürüklersiniz: zamanlayıcı birinde, monitör diğerinde, seyrek açtıklarınız
bir kenarda. Modülün yanındaki güç düğmesi onu
kapatır: yeri korunur, ama çalışmayı bırakır – kısayol yok, işaret yok, arka
planda toplanan bir şey yok.

### Zamanlayıcı ve döngüler

Tek hareketle kurduğunuz nokta matrisli geri sayım: rakamları sürükleyin,
süreyi mikrodalgadaki gibi yazın ya da bir hazır ayar seçin.
Çalışma-mola döngüleri (25/5 Pomodoro, 52/17, 90/15 – ya da kendi
döngünüz), kronometre, başka bir zamanlayıcı denerken çalışan sayacı
saklayan bir cep ve medyanızı da duraklatabilen bitiş uyarısı. Geri sayım
bitince tek bir ses çalar ve sıfırlayana kadar rakamlar yanıp söner.

<div align="center">
<img src="https://hop.tools/screens/tr/timer.webp" width="420" alt="Hop – Zamanlayıcı ve döngüler">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Zaman takibi ve görevler

Görevler projelerde toplanabilir, her biri kendi toplamını taşır ve listenin
üstündeki anahtar bugünü, haftayı ya da tümünü gösterir. Süregelen bir görev,
içinde bulunduğun turu sıfırdan sayar; yanındaki ✓ turu kapatır ve satıra
dönemin toplamı geri gelir. Bir görevi aç, topladığı bütün süre parçaları
orada: süreyi ya da anı değiştir, kimsenin başlatmadığı bir oturumu ekle ya da
birini sil; elle yapılan düzeltmeler de aynı listede, böylece satırlar üstteki
toplamı verir. Biri fazla uzun sürerse, sekiz saatin sonunda bir bant
hatırlatır. Yanında ayrı bir yapılacaklar listesi durur; biten işler dibe
iner.

Birden çok iş aynı anda ilerleyebilir ve menü çubuğunda en son başlatılan saat
görünür.

Bir göreve tıklayın, satır açılsın: ilk satırda tam metin, altında açıklama,
favoriler için bir yıldız. Bir yapılacak öğesi hatırlatma da taşıyabilir – gün,
saat ve tekrarlanacak günler – ve zamanı gelince Hop haber verir: «ertele» ve
«tamam» düğmeli bir bildirim, ses, menü çubuğunda bir işaret; her biri ayrı
açılır.

**Görevleri kendi yapay zekâ ajanınız da ekleyebilir.** Liste sıradan bir JSON
dosyasıdır ve Hop, çalışırken değişiklikleri alır; böylece bir ajan – ya da bir
betik, ya da metin düzenleyicide siz – bir görev ekleyip onun belirdiğini
görebilir. Hop ayrıca bir dosyadaki komutları yürütür ve `hop://` bağlantılarını
anlar: aynı ajan ya da o bağlantılardan biriyle kurulmuş bir kısayol, bir sayaç
başlatabilir, hatırlatmalı bir görev ekleyebilir veya neyin çalıştığını
okuyabilir. Bkz. [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/tr/tracker.webp" width="420" alt="Hop – Zaman takibi ve görevler">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Uyku engelleme

Mac’i 15 dakikadan ∞’a kadar uyanık tutar. “ekran açık kalsın” ekranı da açık tutar.

Kapak düğmesi kapalı kapak modunu Awake’den bağımsız açıp kapatır. ∞ seçmez ve zamanlayıcıyı değiştirmez. kehribar etkin demektir.

Kapak kapalıyken hiçbir uygulama Mac’i uyanık tutmuyorsa sistemin uyku süresi sonunda mod kapanır. ardından uykuya macOS karar verir; fan modu korunur.

Mod, Sistem Ayarları’nda bir kez onaylanan bir arka plan hizmetiyle çalışır. hizmet uykuyu ve fan kontrolünü kendiliğinden geri yükler: prizde değilken pil %10’a düşünce, macOS aşırı ısı bildirince, Hop kapanır ya da çökerse hemen, Hop yanıt vermeyi keserse 90 saniye sonra.

Güncellemeler iki kontrol de kapanana kadar bekler. Mac’i sağlam, havalandırılan bir yüzeye koyun.

<div align="center">
<img src="https://hop.tools/screens/tr/awake.webp" width="420" alt="Hop – Uyku engelleme">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Sistem monitörü

CPU ve GPU yükü ile sıcaklığı, bellek ve swap, ağ, disk, pil sağlığı ve güç
tüketimi – sparkline grafikleriyle canlı değerler, kendi belirlediğiniz renk
eşikleri, °C/°F ve çalışma süresi satırı. Veriler doğrudan macOS'ten gelir ve
yalnızca sekme açıkken güncellenir. Bellek satırı, yalnızca macOS sıkışıklık
bildirdiğinde değil, belleğin çoğu diske indiğinde de uyarır.

<div align="center">
<img src="https://hop.tools/screens/tr/system.webp" width="420" alt="Hop – Sistem monitörü">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

soğutma: otomatik / maksimum / sabit hız / sıcaklığa göre. Manuel kontrol, fanlı ve uyumlu Mac’lerde kullanılabilir.

Yönetici onaylı servis fanları kontrol eder ve kapak kapalı oturumları korur.

güncellemeler iki kontrol de kapanana kadar bekler. Mac’i sağlam, havalandırılan bir yüzeye koyun.

### Pano geçmişi

Kopyaladığınız son 100 (300'e kadar) öğe – metin, görseller ve dosyalar –
tek tıkla yeniden kopyalayın ya da doğrudan önceki uygulamaya yapıştırın.
Kopyalanan dosyalar adıyla saklanır (birden fazlası «ad +N» olarak görünür)
ve yapıştırınca dosyanın kendisi geri gelir. Parolalar ve diğer gizli
girişler asla saklanmaz.

Geçmişi açma kısayolu varsayılan olarak kapalıdır. Ayarlar → kısayollar bölümünden atayın. ⌘1–⌘9 bir sonucu kopyalar; ok tuşları ve enter seçip kopyalar. Escape pencereyi kapatır.

<div align="center">
<img src="https://hop.tools/screens/tr/clipboard.webp" width="420" alt="Hop – Pano geçmişi">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Dosya dönüştürücü

Panele bir grup görsel, PDF, video ya da ses bırakın: çıktı olarak JPEG, PNG,
HEIC, AVIF ve WebP; PDF sıkıştırma; dönüştürmeden önce canlı ve dürüst boyut
tahminiyle HEVC video küçültme. Her şey yerel olarak işlenir. Video
dönüştürülürken yeniden çerçevelenebilir – 9:16, 4:5, kare ya da 16:9;
kırpılarak, bantla ya da kendi bulanık kopyasının üzerinde – ve sıkıştırmanın
kendi seviyesi var, böylece önceden söylenen boyut çıkan boyut oluyor.

Tek düğme klibi gideceği yere göre ayarlar – reels, feed, tiktok, shorts ya da
youtube – kareyi, çözünürlüğü ve sıkıştırmayı platformun kendi önerisine göre
yazar ve ortaya çıkan bit hızını sürgünün yanında gösterir. MKV ve WebM önce
MP4'e yeniden paketlenir (macOS ikisini de açmaz); bunu bir kez inen küçük bir
yardımcı yapar. Pages, Numbers ve Keynote belgelerini toplu olarak
uygulamaların kendisi dışa aktarır: PDF ya da docx, xlsx ve pptx.

Web sayfaları da dönüşüyor: bir adres yapıştır ya da kayıtlı bir sayfa bırak,
PDF, docx, Markdown, RTF veya düz metin olarak çıksın.

<div align="center">
<img src="https://hop.tools/screens/tr/converter.webp" width="480" alt="Hop – Dosya dönüştürücü">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Pencere yöneticisi

Pencereleri yarımlara, çeyreklere, üçte birlere ve ortaya yerleştirin –
bölge simgesine tek tık ya da ⌃⌥ kısayolu yeter; ek bir uygulamaya gerek
yok.

<div align="center">
<img src="https://hop.tools/screens/tr/windows.webp" width="420" alt="Hop – Pencere yöneticisi">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrentler

Aynı panelde hafif bir BitTorrent istemcisi: bir .torrent dosyası
bırakın ya da bir magnet bağlantısı yapıştırın, tam olarak hangi
dosyaların indirileceğini seçin – indirmeden önce, hatta indirme
sırasında bile – duraklatın, sürdürün ve seed yapın; isterseniz 1.0
oranına ulaşınca otomatik dursun. Modül varsayılan olarak kapalıdır;
etkinleştirdiğinizde açık kaynaklı motor, Hop ile yalnızca yerel bir
port üzerinden konuşan küçük ve ayrı bir indirme (~26 MB, imzası
doğrulanmış) olarak alınır. Hop ayrıca .torrent dosyaları ve magnet
bağlantıları için varsayılan uygulama olabilir.

<div align="center">
<img src="https://hop.tools/screens/tr/torrents.webp" width="420" alt="Hop torrentleri – menü çubuğu panelinde hafif BitTorrent istemcisi">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Dosya arşivleri

Modülün satırı bir pencere açar ve bırakma işi o pencerede olur – ⌘V de çalışır,
birden çok dosyayla birlikte. Eklediklerin bir listede bekler, sen düğmeye
basınca çalışır: arşivler açılır, kalan her şey tek bir arşive girer. Sonuç
varsayılan olarak masaüstüne, istersen orijinalin yanına ya da seçtiğin bir
klasöre iner. zip, rar, 7z, tar, tar.gz, tar.bz2, tar.xz ve gz desteklenir; rar
ve 7z için ilk karşılaşmada imzası doğrulanan küçük bir yardımcı (~6 MB) iner.
Hop rar açar ama asla oluşturmaz – format tescillidir. Ayarlardaki «arşivler için varsayılan Hop»,
bir Apple uygulaması ilgilenmiyorsa yalnızca rar'ı sunar ve rar'ı üçüncü taraf
uygulamalardan geri alabilir; zip, 7z ve yerel biçimler Arşiv Yardımcısı'nda kalır.
Modül gizliyken de çalışır ve kart gerçek durumu gösterir, böylece Finder'ın çoktan başka bir uygulamaya verdiği bir varsayılanı asla sahiplenmez. Finder'da bir arşive çift tıklamak onu dosyanın hemen yanında açar, kendi küçük ilerleme penceresinde, ve başarısız bir iş arkasında gizli hiçbir şey bırakmaz. Hop'un açtığı dosyalar üzerinde biçimi yazan kendi simgesini taşır, böylece bir klasör bir bakışta okunur.

<div align="center">
<img src="https://hop.tools/screens/tr/archives.webp" width="480" alt="Hop – Dosya arşivleri">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Belgeler

Dönüştürücü belgeleri öğrendi: markdown → PDF dizgisini Hop'un kendisi yapar,
Word dosyaları (.docx, .doc, .rtf) → PDF ya da markdown, ve bir PDF'in metni
markdown olarak çıkar – taranmış sayfayı Apple'ın Vision'ı okur. Hepsi yerel ve
çevrimdışı; paketlenmiş ofis takımı yok, indirilecek bir şey yok.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Renk damlalığı

Sistem büyüteciyle ekrandaki her rengi alın: renk bir listede kalır, her satır
hex, rgb ve hsl'i kendi sütununda taşır ve tıkladığınız gösterim kopyalanır.
Sıra imlecin altında hiç değişmez, kaç renk saklanacağı ve kaç satır
görüneceği ayarlardadır, ekran kaydı izni de gerekmez: büyüteç tek bir renk
döndürür, başka hiçbir şey değil.

<div align="center">
<img src="https://hop.tools/screens/tr/colors.webp" width="420" alt="Hop – Renk damlalığı">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Metin tanıma

Ekranda bir alan seçin ya da pencereye bir görsel bırakın, ⌘V ile yapıştırın:
içindeki metin ve QR kodlar okunabilen, düzeltilebilen, kopyalanabilen bir
pencerede çıkar ve aynı anda pano geçmişine girer. Satır sonları korunur, tablo
ya da kod parçası okunur kalır. Tanıma Apple'ın Vision'ıdır, tamamen bu Mac'te çalışır.

Sonuçta bir web adresi varsa «bağlantıyı aç» düğmesi çıkar: faturadaki QR
kodun bağlantısı telefona uzanmadan doğrudan tarayıcıda açılır. Yalnızca web
adresleri: taranan kod dışarıdan gelen bir girdidir, bu yüzden telefon
numarası, Wi-Fi parolası ya da kartvizit düz metin olarak kalır.

<div align="center">
<img src="https://hop.tools/screens/tr/recognition.webp" width="480" alt="Hop – Metin tanıma">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Ekran görüntüleri

Bir alanı çerçeveleyin, imlecin altındaki pencereyi ya da tüm ekranı alın — düzenleyici görüntüyle birlikte açılır. Kalem, fosforlu kalem, oklar, şekiller, numaralı adımlar ve metinle işaretleyin, görünmemesi gerekeni bulanıklık ya da mozaik arkasına saklayın — veya gösterdiğiniz yer DIŞINDA her şeyi bulanıklaştırın. Sonra dosyayı kaydedin ya da panoya kopyalayın.

Aynı alan tek tuşla yeniden alınır; aynı ekrandan bir dizi görüntü tam da bunu ister. Görüntü bir sayfa için giydirilebilir: arka plan, çevresinde boşluk, yuvarlak köşeler, gölge, tarayıcı çerçevesi ve metin ya da görsel olarak kendi filigranınız.

<div align="center">
<img src="https://hop.tools/screens/tr/shot.webp" width="480" alt="Hop – Ekran görüntüsü düzenleyici">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Ekranın üzerine çizme

Görüşme, kayıt veya inceleme sırasında doğrudan ekrana çizin: kalem, altındaki metni okunur bırakan geniş fosforlu kalem, oklar, şekiller ve numaralı adımlar. Kaybolan mürekkep, imleci kaldırdıktan birkaç saniye sonra kendiliğinden gider, cümlenin ortasında bir şey temizlemek gerekmez. Büyüteç ve bulanıklaştırma canlı ekranda da çalışır: bir ayrıntıyı büyütüp görüşmedeki herkese gösterin ya da orada olmaması gereken bir adı kapatın.

Tek bir anahtar tıklamaları alttaki uygulamalara geri verirken işaretler ekranda kalır, böylece notlarınız gözünüzün önündeyken çalışmaya devam edersiniz. «Kaydet» ve «kopyala» ekranı çizimle birlikte alır. Tüm ekranı paylaştığınızda karşı taraf işaretleri görür; tek bir paylaşılan pencereyi macOS kendi başına birleştirir ve hiçbir katman ona katılamaz.

<div align="center">
<img src="https://hop.tools/screens/tr/annotate.webp" width="480" alt="Hop – Ekranın üzerine çizme">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Klavye kilidi

1, 5 ya da 15 dakikaya – veya ∞'a – dokunun, tüm klavye yanıt vermeyi bıraksın;
Mac'i kapatmadan, kapağı indirmeden silebilirsiniz. Tam ekran bir örtü ne
olduğunu anlatır, menü çubuğundaki simge klavyeye dönüşür. Dört çıkış yolu var:
örtüdeki düğme, paneldeki düğme, panelin açılması ya da esc + shift'i beş saniye basılı
tutmak. Güç tuşuna kısa basış da yutulur; basılı tutmak Mac'i yine de
kapatır, çünkü onu donanım yapar.

<div align="center">
<img src="https://hop.tools/screens/tr/keyboard.webp" width="480" alt="Hop – Klavye kilidi">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Hız testi

Tek dokunuş, bağlantıyı macOS'un kendi networkQuality'siyle Apple sunucularına karşı ölçer – indirme, yükleme ve yanıt süresi; son sonuç satırda kalır.

<div align="center">
<img src="https://hop.tools/screens/tr/speed.webp" width="420" alt="Hop – Hız testi">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### Menü çubuğu simgesi

Simgede küçük işaretler durur: akan süre, uyku engeli, çalmış bir anımsatıcı, bir VPN
açıkken nokta (hiçbir şey geçmiyorsa turuncu) ve torrentler akarken oklar – renkli ya
da tek renk, her biri kapatılabilir. Hop'un kendi pencereleri açıkken Dock'ta görünür,
böylece bir tık paneli açmadan pencereyi geri getirir; son pencereyle birlikte simge
de gider.

### Temalar, kısayollar ve güvenli mod

Film grenli dokuya sahip koyu ve açık temalar, genel kısayollar, oturum açılışında başlatma ve uygulamayı çökme döngüsünden çıkaran bir güvenli mod – hepsi tek bir ayarlar penceresinde.

<div align="center">
<img src="https://hop.tools/screens/tr/settings.webp" width="480" alt="Hop – Ayarlar">
</div>

### VPN

Mac'inizin bildiği bütün VPN'ler, hangi firmadan olursa olsun, her biri kendi
anahtarıyla. Hop listeyi doğrudan sistem ayarlarından okur: dün kurduğunuz istemci
kendiliğinden görünür, kaldırdığınız kaybolur. Burada eklenecek bir şey yok,
belirli bir firma için destek beklemek de gerekmiyor.

Hiçbir şey açmadan bağlanın ve kesin. Bir tünel ayaktayken menü çubuğu simgesinin
köşesinde, diğer göstergelerin yanında küçük bir nokta yanar, böylece panel kapalıyken
de görünür: bir şeyler geçtiği sürece yeşil, tünel açık olduğu hâlde geri hiçbir şey
gelmiyorsa turuncu. Sessizce ölmüş bir bağlantı böylece sağlam görünmez, hangi satır
olduğunu da panel gösterir. Ada tıklayınca, gerektiği anlar için – bir ülke seçmek ya
da bir ayarı değiştirmek için – o VPN'in kendi penceresi açılır; pencereyi
kapattığınızda Hop uygulamayı yeniden kapatır, böylece haftada iki kez dokunduğunuz
bir anahtar yüzünden Dock'ta ve menü çubuğunda oturmaz. Bağlantı kalır: tüneli
uygulama değil sistem tutar.

Satırda istemcinin kendi bildirdiği şey görünür: adı ve parantez içinde
yapılandırmanın eklediği, genelde ülke. Hop ülkeyi sunucu adresinden tahmin etmez:
adres kaydı aralığın nerede kayıtlı olduğunu söyler, makinenin nerede durduğunu
değil. Kendinden emin bir tavırla söylenen yanlış bir ülke, hiç ülke yazmamaktan
daha kötüdür.

Nokta ayarlardan kapatılabilir; modül de anahtarları da onsuz çalışmaya devam eder.

<div align="center">
<img src="https://hop.tools/screens/tr/vpn.webp" width="420" alt="Hop – VPN anahtarları">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Trafik engelleme

Mac'inizdeki hangi programların internete çıktığını, ve nereye çıktığını görün – ve hangisini isterseniz engelleyin. Bağlanan her program, ulaştığı adreslerle birlikte görünür. Etiketine tek bir tıklama, programın tamamını ağdan keser; onu açın, tek bir adres de kendi başına engellenebilir – örneğin bir lisans denetimi, geri kalan trafiği geçerken. Bir kural, program hiç bağlanmadan önce bile ayarlanabilir: kurulu her uygulama listede yer alır, ve bir dosyadan yüklenen adres listesi (satır başına bir adres, ya da hosts dosyası) tüm programlar için birden engellenir. Paneldeki satır engelleri sayar; arkasındaki pencere gerisini tutar, ve bir satır değiştirdiğinizde yerinde kalır.

Hop bunu, macOS'un tam da bu iş için sağladığı ağ filtresiyle yapar – LuLu ve Little Snitch'in kullandığı türden. İlk seferinde macOS, sistem ayarlarında ona izin vermenizi ister. Filtre bir bağlantının ilk paketinde karar verir ve içine asla bakmaz: bir sunucunun tamamını engeller, hiçbir zaman üzerindeki tek bir sayfayı değil, ve Hop hiçbir şeyin şifresini çözmez. Filtre bir gün dursa, internet çalışmaya devam eder – filtre dönene kadar hiçbir şey engellenmez – ve modülü kapatmak yalnızca sizin engellerinizi durdurur, interneti değil.

Modül varsayılan olarak açıktır ve sessiz kalır: kural yoksa her şey geçer. Yeni bağlantılar için sormak bir ayardır – açıkken, sağ üstteki bir kart, hiçbir kuralın kapsamadığı bir bağlantı için sorar – o adres için mi, yoksa tüm program için mi.

<div align="center">
<img src="https://hop.tools/screens/tr/network.webp" width="560" alt="Hop – trafik engelleme: programlar, adresleri, izin verilen ve engellenen">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Uygulamalar

Gün boyu açtığınız programlar bir ızgarada, Uygulamalar klasörüne uğramadan tek
tıkla. + düğmesine basıp seçin ya da Finder'dan sürükleyin; bir satıra dokuz sığar, en çok sekiz satır.

Bir simgeyi sürükleyerek yerini değiştirin: sarı çizgi hangi iki simgenin
arasına ineceğini gösterir, diğerleri ana ekrandaki gibi yer açar. Düzenleme
düğmesi sallanmayı başlatır, her simgede bir ✕ belirir ve ızgaraya kendi adı
verilebilir; uygulamalarınızı zaten tanıyorsanız simgelerin altındaki adlar da
orada kapatılır. İstediğiniz kadar ızgara tutabilirsiniz – iş bir alanda, gerisi
başka bir alanda – her birinin kendi uygulamaları olur.

Izgaralar modülleri düzenlediğiniz yerde doğar ve silinir: ayarlarda ya da modül
tablosunun kendisinde, oradaki etiketin ✕ işareti bir ızgarayı temelli siler.
Yeni bir ızgara boş başlar ve siz doldurana kadar bunu söyler.

<div align="center">
<img src="https://hop.tools/screens/tr/apps.webp" width="420" alt="Hop – Uygulama ızgarası">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Uygulama kaldırma

Bir uygulamayı satırın üstüne bırakın ya da kurulu olan her şeyin listesinden seçin: otuza yakın yerde bıraktığı her şeyle birlikte gider – application support, önbellekler, tercihler, container'lar, launch agent'lar, eklentiler, kurulum makbuzları ve gerisi. Listedeki her uygulama ne kadar yer kapladığını gösterir, paket ve verisi ayrı ayrı. Çöp kutusundaki bir uygulama da tanınır: kimlik oradaki paketten okunur ya da onu adıyla anan artıklardan çıkarılır.

Hiçbir şey silinmez. Her şey çöp kutusuna gider, yani bir hata bir dosyaya değil bir geri almaya mal olur; macOS'un vermediği şeyler sessizce atlanmaz, nedeniyle birlikte söylenir.

<div align="center">
<img src="https://hop.tools/screens/tr/uninstall.webp" width="480" alt="Hop – Bir uygulamayı bıraktığı her şeyle kaldırma">
</div>

Aynı modül hiçbir şeyi kaldırmadan toparlar da: önbellek tutan her uygulama, büyükler önce; İndirilenler'de, Masaüstü'nde ve Belgeler'de kalan kurulum dosyaları; yıllar önce silinmiş uygulamaların verileri; ve boyutuyla birlikte çöp kutusu. Tek kutucuk koca bir bölümü alır. Bilerek dokunmadığı şeyler de listelenir – önbellekle verinin aynı klasörde durduğu bir container, bir mesajlaşma uygulamasının yirmi gigabaytı gibi: hangi yarısının atılabileceğini yalnızca o uygulama bilir.

<div align="center">
<img src="https://hop.tools/screens/tr/clean.webp" width="480" alt="Hop – Önbellek, kurulum dosyaları, artıklar ve çöp kutusu">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Ses

Ses aygıtlarını seçer ve ses düzeyini ayarlar. Yalnızca bu mikrofon sessize alınır; başka mikrofon kullanan uygulamalar etkilenmez

En fazla 10 saniye kaydeder. Durdurup dinleyin. Kayıt, pencere kapanana kadar bellekte kalır. Varsayılan, macOS’te seçilen aygıtları kullanır.

Her uygulamayı ayrı kontrol etmek için mikseri başlatın. her girişte %200’e kadar kazanç, gürültü giderme ve bas vardır. işlenmiş karışım için uygulamada Hop Input seçin. pencere kapandıktan sonra mikser çalışmaya devam eder; girişleri serbest bırakmak için durdurun.

## Diller

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – uygulama kurulumdan itibaren sistem
dilinize uyar.

## Projeye destek olun

Hop ücretsiz ve öyle kalacak. Menü çubuğunda bir yer hak ettiyse, gönüllü bir
katkı yeni özelliklerin çıkmasına ve mevcut olanların cilalanmasına yardım eder –
satın aldığı tek şey zaman.

**[→ Hop'a destek ol](https://web.tribute.tg/d/Nvk)**

## Gizlilik – ve izinleri neden gönül rahatlığıyla verebilirsin

**Hop hiçbir şey toplamaz. Ne şimdi ne sonra.** Kendi sunucusu yok, analitiği
yok, telemetrisi yok, hesabı yok, çökme raporu yok. Aşağıdaki her izni macOS
yalnızca ona ihtiyaç duyan özelliği gerçekten kullandığında sorar ve izin tam da
o özellik çalışsın diye vardır – yan yolda hiçbir şey toplanmaz. Buna inanmak
zorunda değilsin: uygulama açık kaynak, toplayacak kod zaten yok. Bu depoda bir
izleme SDK'sı ya da analitik çağrısı ara – bulamayacaksın.

Her şey yerel çalışır: sunucu yok, analitik yok, hesap yok. Uygulama
ağa yalnızca güncellemeleri denetlemek için, yerleşik hız testini
çalıştırdığınızda ve – torrent modülünü etkinleştirirseniz – motoru
bir kez indirmek ve torrent trafiğinin kendisini taşımak için çıkar.
Güncelleme denetimi yalnızca kullandığınız sürümü gönderir; sizi ya da
Mac'inizi tanımlayan hiçbir şey göndermez. Güncellemeler ve torrent motoru
imzalı arşivler olarak gelir ve kurulmadan önce Ed25519 imzasıyla doğrulanır.

Yukarıdaki `downloads` rozeti, her sürüm dosyasının her indirilişini toplar —
Apple Silicon ve Intel disk imajları ile zip yapılarını birlikte. Her indirme
sayılır; beş sürümü elle indirmiş bir Mac beş eder, çünkü uygulama oraya beş
kez ulaşmıştır. Otomatik güncellemeler bu sayıya girmez, çünkü güncelleyici
onları hop.tools'tan alır ve sürüm dosyalarına hiç dokunmaz; zip'in yanında
gelen imza dosyaları da girmez. Sayımı GitHub'ın kendisi dosya dosya tutar;
yani bu sayı için senin hakkında hiçbir şey ölçülmez: uygulama hiçbir kimlik
göndermez ve bu sitenin hiçbir kaydı sayıya karışmaz.

## İzinler

Hop bir izni ancak onu gerektiren özelliği gerçekten kullandığında ister;
uygulamanın ayarlar penceresi hepsini güncel durumlarıyla listeler:

- **mikrofon** – düzeyi test etmek için macOS ayarlarından mikrofon erişimine izin verin

- **ağ – hop.tools** – güncelleme aramak ve indirmek, ayrıca iki isteğe
  bağlı yardımcı (torrent motoru ve 7-Zip arşivleyici)
- **ağ – torrentler, hız testi** – torrent modülü açıkken diğer eşlerle trafik;
  hız testi macOS'un networkQuality aracıyla Apple sunucularına yapılır
- **erişilebilirlik** – alttaki uygulamaya yapıştırmak, pencere yöneticisi ve
  klavye kilidi
- **ekran kaydı** – bir alan seçerken metin tanıma, ekran görüntüleri, ayrıca
  çizim katmanındaki büyüteç ve bulanıklaştırma; renk damlalığının buna
  ihtiyacı yok
- **bildirimler** – zamanlayıcı uyarısı ve tamamlanan torrent
- **ağ filtresi** – bir kez, trafik engelleme için: macOS, Hop'un filtresine sistem ayarlarında izin vermeni ister; gördüğü şey bu Mac'te kalır
- **yönetici parolası** – bir kez, kapak kapalı modu için (pmset yalnızca root)
- **girişte aç** – sen açana kadar kapalı

Açmadığın bir modül için hiçbir şey sorulmaz. Açılışta gelebilecek tek istek ağ filtresidir, bir kez, trafik engellemeni getiren güncellemeden sonra: o modül varsayılan olarak açıktır.
Analiz yok, telemetri yok, hesap yok, çökme raporu yok: hop.tools'a
yalnızca daha yeni bir sürüm olup olmadığını sormak için bağlanılır – ve kabul
edersen onu ya da iki isteğe bağlı yardımcıdan birini indirmek için. Geri kalan
her şey bu Mac'te kalır: pano geçmişi, tutulan süre, yapılacaklar listesi,
tanınan metin ve alınan renkler.

Yukarıdaki her izin, bir özellik çalışsın diye var – başka hiçbir şey için değil.
Buna inanmak zorunda değilsin: Hop açık kaynak, toplayacak kod zaten yok – bu
deposunda oku. Uygulamanın ayarlar penceresinde «uygulama izinleri» bölümü var:
aynı liste ve her iznin güncel durumu.

1.10.0'a güncellemek tüm izinleri bir kez siler ve yeniden ister. İzin bir kod
imzasına bağlıdır ve Hop'unki Apple imzaladığında değişti: eski imzaya verilen
izinler listede duruyordu ama artık çalışmıyordu. 1.10.0'dan itibaren
güncellemeyi atlatırlar.

Web sitesi: [hop.tools](https://hop.tools)

## Ücretsiz, peki neden

Hop tamamen ücretsiz: deneme yok, pro sürüm yok, uygulama içi satın alma yok.
Reklam yok, veri toplama yok, hesap yok – para kazanılacak da satılacak da bir
şey yok. Bu kişisel bir proje: Hop'u kendim için yaptım, her gün kullanıyorum
ve sadece paylaşıyorum. İşine yararsa, sen de başkasına ilet. Ve katkıda
bulunmak istersen, artık Hop'a destek olmanın bir yolu var – tamamen bir
hediye, karşılığında hiçbir şey beklemeden.

## Kaynaktan derleme

Swift Package Manager, macOS 14+, harici bağımlılık yok:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

Geliştirme akışı, sürüm hattı ve davranış spesifikasyonu
[docs/development.md](../development.md) ve [docs/spec.md](../spec.md)
dosyalarında.

## Projeye destek olun

Üç yol, hepsi makbul:

- **[Bir katkıyla Hop'a destek ol](https://web.tribute.tg/d/Nvk)** – doğrudan yeni
  özelliklere ve düzeltmelere gider. Gönüllü, ödülsüz, ücretli hiçbir şey yok:
  her modül herkes için aynı.
- **[Depoya yıldız ver](https://github.com/antonyshakirov/hop/stargazers)** –
  başkaları onu yıldızlarla buluyor.
- **[Issue aç](https://github.com/antonyshakirov/hop/issues)** – bir hata bildirimi
  ya da bir fikir de en az o kadar değerli.

## Yazar ve lisans

[Anton Shakirov](https://www.antonshakirov.com/en) tarafından yapıldı.
[MIT lisansı](../../LICENSE) ile yayımlandı: özgürce kullanın ve
değiştirin, telif hakkı bildirimini koruyun – uygulamayı kendi
çalışmanız gibi sunmak lisans ihlalidir.
