# HFK Plasma

KDE Plasma 6 için beş koyu masaüstü teması. Her biri bütün bir masaüstüdür: ayrı parçalardan oluşan bir dock; ağ, Bluetooth,
ses, müzik, pano, bildirim ve takvim panelleri; bunlara uyan pencere çerçeveleri, renkler, simgeler, kilit ekranı resmi ve
duvar kâğıdı.

[English](README.md)

![Duman](designs/duman/preview-large.jpg)

## Kurulum

Plasma oturumunda bir terminal aç ve şunu çalıştır:

```sh
curl -fsSL https://raw.githubusercontent.com/hasan-furkan/hfk-plasma/main/install.sh | bash
```

Hangi temayı istediğini sorar. Boş bırakırsan resimlerden seçersin. Panelin bir an kaybolur ve dock olarak geri gelir.

Yönetici parolası istemez, her şey ev klasörüne kurulur. İlk tema takılmadan önce ayarların yedeklenir.

**Gerekenler:** KDE Plasma 6 (Wayland) ve Python 3.9 ya da yenisi. Temalar Plasma 6.6 (Kubuntu) üzerinde geliştirildi ve
denendi. Eksik bir şey varsa kurulum onu söyler ve hiçbir şeyi değiştirmeden durur.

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

Terminal komutu bulamazsa oturumu kapatıp aç ya da `~/.local/bin/hfk-plasma` yaz.

## Güncellemek

Kurulum komutunu yeniden çalıştır.

## Kaldırmak

`hfk-plasma uninstall`. Eski masaüstün geri gelir, ayarlarının yedekleri `~/.local/share/hfk-plasma-backups` klasöründe kalır.

## Bilmen iyi olur

- **Dil.** Dock'lar, komut ve kurulum İngilizce ve Türkçe konuşur, sisteminin diline uyar. Öbür dillerde İngilizce görünür.
- **Ekranı kaplayan pencereler.** Duman, üstündeki pencerenin rengini alır. Bunun için o pencerenin en alt iki piksel satırına
  bir an bakar. Yalnız renk bellekte tutulur, hiçbir şey kaydedilmez ya da gönderilmez.
- **Dock görünmezse** oturumu kapatıp aç. Yine yoksa `hfk-plasma restore` çalıştır ve Plasma sürümünü yazarak bir issue aç.

## Lisans

Kendi işimiz [MIT lisansıyla](LICENSE) dağıtılır. Duvar kâğıtları yapay zekâ ile üretildi. Kaynaklar [NOTICE.md](NOTICE.md)
dosyasında. Bu bağımsız bir projedir, KDE ile bağlantısı yoktur.
