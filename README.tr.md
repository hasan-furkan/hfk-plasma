# HFK Plasma

KDE Plasma 6 için beş koyu masaüstü teması. Her biri bütün bir masaüstüdür: ayrı parçalardan oluşan bir dock; ağ, Bluetooth,
ses, müzik, pano, bildirim ve takvim panelleri; bunlara uyan pencere çerçeveleri, renkler, simgeler, kilit ekranı resmi ve
duvar kâğıdı.

[English](README.md)

![Duman](designs/duman/preview-large.jpg)

| Şafak | Mono |
|---|---|
| ![Şafak](designs/safak/preview-large.jpg) | ![Mono](designs/mono/preview-large.jpg) |
| **Ada** | **Berrak** |
| ![Ada](designs/ada/preview-large.jpg) | ![Berrak](designs/berrak/preview-large.jpg) |

## Kurulum

Plasma oturumunda bir terminal aç ve şunu çalıştır:

```sh
curl -fsSL https://raw.githubusercontent.com/hasan-furkan/hfk-plasma/main/install.sh | bash
```

Hangi temayı istediğini sorar. Boş bırakırsan resimlerden seçersin. Panelin bir an kaybolur ve dock olarak geri gelir.

Önce dosyalara bakmak istersen git ile:

```sh
git clone https://github.com/hasan-furkan/hfk-plasma.git
cd hfk-plasma
./install.sh
```

Yönetici parolası istemez, her şey ev klasörüne kurulur. İlk tema takılmadan önce ayarların yedeklenir.

**Gerekenler:** KDE Plasma 6 (Wayland) ve Python 3.9 ya da yenisi. Temalar Plasma 6.6 (Kubuntu) üzerinde geliştirildi ve
denendi. Dock'un onsuz çalışamayacağı bir şey eksikse kurulum onu söyler ve hiçbir şeyi değiştirmeden durur. Yalnız bir
panel boş kalacaksa eksik parçayı söyler ve devam eder.

**Yazı tipleri** isteğe bağlı: IBM Plex, Ubuntu Sans, Space Grotesk. Yoksa sisteminin yazısı kullanılır.

## Temayı değiştirmek

Dock'a sağ tıkla ve **Görünüm**'ü seç. Uygulama menüsündeki **Görünüm** ve Sistem Ayarları > Global Tema da aynı işi görür.

| Komut | |
|---|---|
| `hfk-plasma` | temaları listeler, takılı olanı söyler |
| `hfk-plasma use <tema>` | temayı takar: `duman`, `safak`, `mono`, `ada`, `berrak` |
| `hfk-plasma picker` | temaları resimleriyle gösterir |
| `hfk-plasma restore` | eski masaüstüne döner, temalar kurulu kalır |
| `hfk-plasma uninstall` | eski masaüstüne döner ve kurulan her şeyi siler |

`restore`, masaüstü hiç açılmazsa metin konsolundan da (Ctrl+Alt+F3) çalışır; eski masaüstün bir sonraki oturumda görünür.

Terminal komutu bulamazsa oturumu kapatıp aç ya da `~/.local/bin/hfk-plasma` yaz.

## Güncellemek

Kurulum komutunu yeniden çalıştır.

## Kaldırmak

`hfk-plasma uninstall` ya da komut olmadan:

```sh
curl -fsSL https://raw.githubusercontent.com/hasan-furkan/hfk-plasma/main/uninstall.sh | bash
```

Eski masaüstün geri gelir, ayarlarının yedekleri `~/.local/share/hfk-plasma-backups` klasöründe kalır.

## Bilmen iyi olur

- **Dil.** Dock'lar, komut ve kurulum İngilizce ve Türkçe konuşur, sisteminin diline uyar. Öbür dillerde İngilizce görünür.
- **Ekranı kaplayan pencereler.** Duman, üstündeki pencerenin rengini alır. Bunun için o pencerenin en alt iki piksel satırına
  bir an bakar. Yalnız renk bellekte tutulur, hiçbir şey kaydedilmez ya da gönderilmez.
- **Müzik.** Müzik parçası, kendini masaüstüne bildiren her oynatıcıyla çalışır, tarayıcılar dahil. Bazı oynatıcılar kapağı
  internet adresi olarak verir; resim o zaman oradan yüklenir. Dock'lardaki
  başka hiçbir şey kendiliğinden internete bağlanmaz.
- **Dock görünmezse** oturumu kapatıp aç. Yine yoksa `hfk-plasma restore` çalıştır ve Plasma sürümünü yazarak bir issue aç.

## Lisans

Kendi işimiz [MIT lisansıyla](LICENSE) dağıtılır. Duvar kâğıtları yapay zekâ ile üretildi. Kaynaklar [NOTICE.md](NOTICE.md)
dosyasında. Bu bağımsız bir projedir, KDE ile bağlantısı yoktur.
