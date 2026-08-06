# NovaStore — E-Ticaret Veri Yönetim Sistemi

Veri Tabanı ve SQL dersi dönem projesi. Kurgusal bir e-ticaret sitesi olan
**NovaStore** için ilişkisel bir veri tabanı tasarlanmış, örnek veriyle
doldurulmuş ve yönetim raporları SQL sorgularıyla hazırlanmıştır.

Tüm kodlar gerçek bir SQL Server örneği üzerinde çalıştırılarak doğrulanmıştır.

![NovaStoreDB ilişki diyagramı](DehaEdebaliCapar_NovaStore_Proje.png)

## İçerik

| Dosya | Açıklama |
|---|---|
| [`DehaEdebaliCapar_NovaStore_Proje.sql`](DehaEdebaliCapar_NovaStore_Proje.sql) | Projenin tamamı — DDL, DML, sorgular, view ve yedekleme |
| [`DehaEdebaliCapar_NovaStore_Proje.docx`](DehaEdebaliCapar_NovaStore_Proje.docx) | 14 sayfalık rapor: kodlar, sonuç tabloları ve açıklamalar |
| [`DehaEdebaliCapar_NovaStore_Proje.png`](DehaEdebaliCapar_NovaStore_Proje.png) | Tabloların ilişkisel yapısı (ER diyagramı) |

## Veri tabanı yapısı

Beş tablo ve dört yabancı anahtar ilişkisinden oluşur:

| Tablo | Rolü |
|---|---|
| `Categories` | Ürün kategorileri |
| `Products` | Ürünler — `Categories`'e bağlı |
| `Customers` | Müşteriler — `Email` sütunu `UNIQUE` |
| `Orders` | Siparişler — `Customers`'a bağlı |
| `OrderDetails` | Ara tablo — `Orders` ve `Products`'ı bağlar |

`Orders` ile `Products` arasında doğrudan bağlantı yoktur. Bir sipariş birden çok
ürün, bir ürün de birden çok sipariş içerebileceği için bu çok-a-çok (N:N) ilişki
`OrderDetails` ara tablosu üzerinden iki adet bire-çok (1:N) ilişkiye
indirgenmiştir.

Tasarımda öne çıkan kararlar:

- Parasal alanlarda `FLOAT` yerine `DECIMAL(10,2)` — yuvarlama hatası oluşmaz
- Veri bütünlüğü uygulama koduna değil, `FOREIGN KEY` / `UNIQUE` / `DEFAULT`
  kısıtlarına bırakılmıştır
- Veri tabanı `Turkish_CI_AS` harmanlamasıyla oluşturulmuştur; `ş, ğ, ı, ö, ü, ç`
  karakterleri `varchar` sütunlarda sorunsuz saklanır

## Sorgular

| # | Rapor | Kullanılan |
|---|---|---|
| 1 | Stoğu 20'den az olan ürünler | `WHERE`, `ORDER BY` |
| 2 | Müşteri / sipariş listesi | `INNER JOIN` |
| 3 | Bir müşterinin aldığı ürünler | 5 tablo zincirleme `JOIN` |
| 4 | Kategori başına ürün sayısı | `LEFT JOIN`, `GROUP BY`, `COUNT()` |
| 5 | Müşteri bazında toplam ciro | `SUM()`, `GROUP BY` |
| 6 | Siparişten bu yana geçen gün | `DATEDIFF()`, `GETDATE()` |
| + | Tutar tutarlılık kontrolü | Korelasyonlu alt sorgu |

Son sorgu, `Orders.TotalAmount` değerinin sipariş detaylarından hesaplanan
gerçek tutara eşit olduğunu doğrular — on siparişin tamamında fark `0.00`'dır.

## Çalıştırma

Proje T-SQL ile yazılmıştır ve SQL Server üzerinde çalışır. Windows'ta SSMS ile
`.sql` dosyasını açıp çalıştırmak yeterlidir.

### macOS / Linux (Docker ile)

Apple Silicon Mac'te SQL Server yerel olarak kurulamaz; Docker üzerinden
çalıştırılır. Bu proje aşağıdaki ortamda geliştirilmiştir:

```bash
brew install colima docker sqlcmd
```

```bash
colima start --cpu 2 --memory 4
```

Container'ı başlat (şifreyi kendin belirle — en az 8 karakter, büyük/küçük harf
ve rakam içermeli):

```bash
docker run -d --name novastore-sql -e "ACCEPT_EULA=1" -e "MSSQL_SA_PASSWORD=$SA_PASSWORD" -e "MSSQL_PID=Developer" -p 1433:1433 mcr.microsoft.com/azure-sql-edge:latest
```

Scripti çalıştır:

```bash
sqlcmd -S localhost,1433 -U sa -P "$SA_PASSWORD" -N disable -i DehaEdebaliCapar_NovaStore_Proje.sql
```

> `-N disable` gereklidir: container'ın kendi imzaladığı sertifikayı güncel
> `sqlcmd` sürümü reddeder. Yerel test ortamı olduğu için TLS kapatılabilir.

Bilgisayar yeniden başladıktan sonra `colima start` ve
`docker start novastore-sql` komutlarını tekrar çalıştırmak gerekir.

### Yedekleme hakkında not

`.sql` dosyasındaki `BACKUP DATABASE` komutu, yönergede istendiği gibi Windows
yolunu (`C:\Yedek\`) hedefler. Linux container'da bu yol bulunmadığı için
yedekleme, söz dizimi aynı kalacak şekilde yalnızca dosya yolu değiştirilerek
çalıştırılmıştır:

```sql
BACKUP DATABASE NovaStoreDB
TO DISK = '/var/opt/mssql/yedek/NovaStoreDB.bak'
WITH FORMAT, INIT, NAME = 'NovaStoreDB - Tam Yedek', STATS = 10;
```

Sonuç: 506 sayfa, 4.1 MB, başarıyla tamamlandı.

## Geliştirme ortamı

| Bileşen | Sürüm / Not |
|---|---|
| Veri tabanı motoru | Azure SQL Edge (SQL Server motoru, arm64 native) |
| Container çalışma zamanı | Colima + Docker |
| İstemci | sqlcmd 1.10.0 |
| Harmanlama | `Turkish_CI_AS` |
| Veri hacmi | 5 kategori · 12 ürün · 6 müşteri · 10 sipariş · 18 sipariş detayı |
