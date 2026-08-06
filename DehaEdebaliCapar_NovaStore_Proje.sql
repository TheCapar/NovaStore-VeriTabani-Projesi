/* ==========================================================================
   PROJE      : NovaStore E-Ticaret Veri Yonetim Sistemi
   VERI TABANI: NovaStoreDB
   PLATFORM   : Microsoft SQL Server (T-SQL)
   OGRENCI    : Deha Edebali Capar
   ==========================================================================
   ICINDEKILER
     BOLUM 1 : Veri Tabani Tasarimi (DDL  - CREATE DATABASE / CREATE TABLE)
     BOLUM 2 : Veri Girisi          (DML  - INSERT)
     BOLUM 3 : Sorgulama ve Analiz  (DQL  - SELECT / JOIN / GROUP BY)
     BOLUM 4 : Ileri Seviye Nesneler(VIEW - BACKUP DATABASE)
   ========================================================================== */


/* ==========================================================================
   BOLUM 1 : VERI TABANI TASARIMI (LOGICAL DESIGN VE DDL)
   ========================================================================== */

-- 1. VERI TABANI OLUSTURMA -------------------------------------------------
-- Script'in tekrar tekrar calistirilabilmesi icin once varsa eski veri
-- tabanini siliyoruz. SINGLE_USER, acik baglantilari keserek silme islemine
-- izin verir.
USE master;
GO

IF DB_ID('NovaStoreDB') IS NOT NULL
BEGIN
    ALTER DATABASE NovaStoreDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE NovaStoreDB;
END
GO

-- Turkce karakterlerin (i, s, g, u, o, c) dogru saklanmasi icin veri tabani
-- Turkish_CI_AS collation'i ile olusturuluyor. (CI = buyuk/kucuk harf duyarsiz)
CREATE DATABASE NovaStoreDB COLLATE Turkish_CI_AS;
GO

USE NovaStoreDB;
GO


-- 2. TABLO GEREKSINIMLERI --------------------------------------------------
-- ONEMLI: Tablolar Foreign Key bagimliligina gore siralanmistir.
-- Once ana (parent) tablolar: Categories, Customers
-- Sonra bagimli (child) tablolar: Products, Orders, OrderDetails


-- A. TABLO: Categories (Kategoriler) --------------------------------------
CREATE TABLE Categories
(
    CategoryID   INT IDENTITY(1,1) NOT NULL,   -- Otomatik artan birincil anahtar
    CategoryName VARCHAR(50)       NOT NULL,   -- Bos gecilemez

    CONSTRAINT PK_Categories PRIMARY KEY (CategoryID)
);
GO


-- C. TABLO: Customers (Musteriler) ----------------------------------------
-- Not: Products tablosu Categories'e bagimli oldugu icin, bagimsiz olan
-- Customers tablosunu burada olusturmak da mumkundur.
CREATE TABLE Customers
(
    CustomerID INT IDENTITY(1,1) NOT NULL,     -- Otomatik artan birincil anahtar
    FullName   VARCHAR(50)       NOT NULL,     -- Musteri adi soyadi
    City       VARCHAR(20)       NULL,         -- Sehir bilgisi
    Email      VARCHAR(100)      NOT NULL,     -- E-posta adresi

    CONSTRAINT PK_Customers  PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email)   -- Benzersiz olmali
);
GO


-- B. TABLO: Products (Urunler) --------------------------------------------
CREATE TABLE Products
(
    ProductID   INT IDENTITY(1,1) NOT NULL,    -- Otomatik artan birincil anahtar
    ProductName VARCHAR(100)      NOT NULL,    -- Bos gecilemez
    Price       DECIMAL(10,2)     NULL,        -- Urun fiyati
    Stock       INT               NOT NULL
                CONSTRAINT DF_Products_Stock DEFAULT (0),  -- Varsayilan deger 0
    CategoryID  INT               NULL,        -- Yabanci anahtar

    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID)
        REFERENCES Categories (CategoryID)
);
GO


-- D. TABLO: Orders (Siparisler) -------------------------------------------
CREATE TABLE Orders
(
    OrderID     INT IDENTITY(1,1) NOT NULL,    -- Otomatik artan birincil anahtar
    CustomerID  INT               NULL,        -- Yabanci anahtar
    OrderDate   DATETIME          NOT NULL
                CONSTRAINT DF_Orders_OrderDate DEFAULT (GETDATE()), -- Varsayilan: bugun
    TotalAmount DECIMAL(10,2)     NULL,        -- Toplam siparis tutari

    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES Customers (CustomerID)
);
GO


-- E. TABLO: OrderDetails (Siparis Detaylari - Ara Tablo) ------------------
-- Orders ile Products arasindaki "cok-a-cok" iliskiyi cozen ara tablodur.
CREATE TABLE OrderDetails
(
    DetailID  INT IDENTITY(1,1) NOT NULL,      -- Otomatik artan birincil anahtar
    OrderID   INT               NULL,          -- Yabanci anahtar -> Orders
    ProductID INT               NULL,          -- Yabanci anahtar -> Products
    Quantity  INT               NULL,          -- Kac adet alindigi

    CONSTRAINT PK_OrderDetails PRIMARY KEY (DetailID),
    CONSTRAINT FK_OrderDetails_Orders FOREIGN KEY (OrderID)
        REFERENCES Orders (OrderID),
    CONSTRAINT FK_OrderDetails_Products FOREIGN KEY (ProductID)
        REFERENCES Products (ProductID)
);
GO


/* ==========================================================================
   BOLUM 2 : VERI GIRISI (DML - INSERT)
   ========================================================================== */

-- GOREV 1: 5 adet Kategori ekleyin ----------------------------------------
INSERT INTO Categories (CategoryName) VALUES
    ('Elektronik'),      -- CategoryID = 1
    ('Giyim'),           -- CategoryID = 2
    ('Kitap'),           -- CategoryID = 3
    ('Kozmetik'),        -- CategoryID = 4
    ('Ev ve Yaşam');     -- CategoryID = 5
GO


-- GOREV 2: Her kategoriye ait olacak sekilde 12 Urun ekleyin --------------
INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
    ('Kablosuz Kulaklık',        1299.90, 15, 1),   -- Elektronik
    ('Akıllı Telefon',          24999.00,  8, 1),   -- Elektronik
    ('Dizüstü Bilgisayar',      32450.50,  5, 1),   -- Elektronik
    ('Erkek Deri Ceket',         2450.00, 12, 2),   -- Giyim
    ('Kadın Spor Ayakkabı',      1875.75, 30, 2),   -- Giyim
    ('Unisex Sweatshirt',         649.99, 45, 2),   -- Giyim
    ('Suç ve Ceza',               145.50, 60, 3),   -- Kitap
    ('Veri Tabanı Yönetimi',      320.00, 18, 3),   -- Kitap
    ('Nemlendirici Krem',         429.90, 25, 4),   -- Kozmetik
    ('Parfüm 100 ml',            1150.00,  7, 4),   -- Kozmetik
    ('Robot Süpürge',            8999.00,  4, 5),   -- Ev ve Yaşam
    ('Çelik Tencere Seti',       2299.90, 19, 5);   -- Ev ve Yaşam
GO


-- GOREV 3: 6 adet Musteri kaydi olusturun ---------------------------------
INSERT INTO Customers (FullName, City, Email) VALUES
    ('Ahmet Yılmaz',  'İstanbul', 'ahmet.yilmaz@novamail.com'),   -- CustomerID = 1
    ('Ayşe Demir',    'Ankara',   'ayse.demir@novamail.com'),     -- CustomerID = 2
    ('Mehmet Kaya',   'İzmir',    'mehmet.kaya@novamail.com'),    -- CustomerID = 3
    ('Zeynep Şahin',  'Bursa',    'zeynep.sahin@novamail.com'),   -- CustomerID = 4
    ('Can Öztürk',    'Antalya',  'can.ozturk@novamail.com'),     -- CustomerID = 5
    ('Elif Arslan',   'İstanbul', 'elif.arslan@novamail.com');    -- CustomerID = 6
GO


-- GOREV 4: Farkli tarihlerde 10 Siparis ekleyin ---------------------------
-- OrderDate icin DEFAULT GETDATE() tanimli olmasina ragmen, zaman analizi
-- yapabilmek amaciyla tarihler bilerek gecmise donuk olarak giriliyor.
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
    (1, '2025-11-12',  1590.90),   -- OrderID = 1  | Ahmet Yılmaz
    (2, '2025-12-03',  3175.73),   -- OrderID = 2  | Ayşe Demir
    (3, '2026-01-18', 24999.00),   -- OrderID = 3  | Mehmet Kaya
    (1, '2026-02-09',  2009.80),   -- OrderID = 4  | Ahmet Yılmaz
    (4, '2026-03-22', 35050.30),   -- OrderID = 5  | Zeynep Şahin
    (5, '2026-04-05', 11298.90),   -- OrderID = 6  | Can Öztürk
    (2, '2026-05-14',   960.00),   -- OrderID = 7  | Ayşe Demir
    (6, '2026-06-01',  3099.99),   -- OrderID = 8  | Elif Arslan
    (3, '2026-06-27',   902.00),   -- OrderID = 9  | Mehmet Kaya
    (1, '2026-07-15',  5029.70);   -- OrderID = 10 | Ahmet Yılmaz
GO


-- GOREV 4 (devami): Siparislere ait Siparis Detaylari ---------------------
-- TotalAmount degerleri asagidaki (Price * Quantity) toplamlariyla birebir
-- tutarlidir; kontrolu Bolum 3'un sonundaki dogrulama sorgusu ile yapilir.
INSERT INTO OrderDetails (OrderID, ProductID, Quantity) VALUES
    ( 1,  1, 1),   -- Kablosuz Kulaklık   x1
    ( 1,  7, 2),   -- Suç ve Ceza         x2
    ( 2,  5, 1),   -- Kadın Spor Ayakkabı x1
    ( 2,  6, 2),   -- Unisex Sweatshirt   x2
    ( 3,  2, 1),   -- Akıllı Telefon      x1
    ( 4,  9, 2),   -- Nemlendirici Krem   x2
    ( 4, 10, 1),   -- Parfüm 100 ml       x1
    ( 5,  3, 1),   -- Dizüstü Bilgisayar  x1
    ( 5,  1, 2),   -- Kablosuz Kulaklık   x2
    ( 6, 11, 1),   -- Robot Süpürge       x1
    ( 6, 12, 1),   -- Çelik Tencere Seti  x1
    ( 7,  8, 3),   -- Veri Tabanı Yönetimi x3
    ( 8,  4, 1),   -- Erkek Deri Ceket    x1
    ( 8,  6, 1),   -- Unisex Sweatshirt   x1
    ( 9,  7, 4),   -- Suç ve Ceza         x4
    ( 9,  8, 1),   -- Veri Tabanı Yönetimi x1
    (10, 12, 2),   -- Çelik Tencere Seti  x2
    (10,  9, 1);   -- Nemlendirici Krem   x1
GO


/* ==========================================================================
   BOLUM 3 : SORGULAMA VE ANALIZ (DQL - SELECT VE JOINS)
   ========================================================================== */

-- SORU 1 : TEMEL LISTELEME ------------------------------------------------
-- Stok miktari 20'den az olan urunlerin adini ve stok miktarini,
-- stok miktarina gore AZALAN sirada listeleyin.
-- Kullanilanlar: SELECT, WHERE, ORDER BY
SELECT
    ProductName AS [Ürün Adı],
    Stock       AS [Stok Miktarı]
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;
GO


-- SORU 2 : VERI BIRLESTIRME (JOIN) ---------------------------------------
-- Hangi musteri, hangi tarihte siparis vermis?
-- Musteri Adi, Sehir, Siparis Tarihi ve Toplam Tutar gorunsun.
-- Kullanilanlar: INNER JOIN (Customers + Orders)
SELECT
    c.FullName    AS [Müşteri Adı],
    c.City        AS [Şehir],
    o.OrderDate   AS [Sipariş Tarihi],
    o.TotalAmount AS [Toplam Tutar]
FROM Customers AS c
INNER JOIN Orders AS o
        ON c.CustomerID = o.CustomerID
ORDER BY o.OrderDate;
GO


-- SORU 3 : COKLU BIRLESTIRME VE DETAY RAPORU ------------------------------
-- "Ahmet Yılmaz" isimli musterinin aldigi urunlerin isimlerini,
-- fiyatlarini ve kategorilerini listeleyin.
-- Kullanilanlar: 5 tablonun zincirleme JOIN'i
--   Customers -> Orders -> OrderDetails -> Products -> Categories
SELECT
    c.FullName    AS [Müşteri Adı],
    o.OrderDate   AS [Sipariş Tarihi],
    p.ProductName AS [Ürün Adı],
    p.Price       AS [Fiyat],
    od.Quantity   AS [Adet],
    k.CategoryName AS [Kategori]
FROM Customers AS c
INNER JOIN Orders       AS o  ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails AS od ON o.OrderID    = od.OrderID
INNER JOIN Products     AS p  ON od.ProductID = p.ProductID
INNER JOIN Categories   AS k  ON p.CategoryID = k.CategoryID
WHERE c.FullName = 'Ahmet Yılmaz'
ORDER BY o.OrderDate;
GO


-- SORU 4 : GRUPLAMA VE AGGREGATE FONKSIYONLAR -----------------------------
-- Hangi kategoride toplam kac adet urunumuz var?
-- LEFT JOIN kullanildigi icin, hic urunu olmayan bir kategori olsaydi
-- listede 0 degeri ile yine de gorunurdu.
-- Kullanilanlar: LEFT JOIN, GROUP BY, COUNT()
SELECT
    k.CategoryName        AS [Kategori],
    COUNT(p.ProductID)    AS [Ürün Sayısı]
FROM Categories AS k
LEFT JOIN Products AS p
       ON k.CategoryID = p.CategoryID
GROUP BY k.CategoryName
ORDER BY [Ürün Sayısı] DESC;
GO


-- SORU 5 : CIRO ANALIZI (ZOR) ---------------------------------------------
-- Her musterinin sirkete kazandirdigi toplam ciro nedir?
-- En cok harcama yapandan en aza dogru siralanir.
-- Kullanilanlar: SUM(), GROUP BY, ORDER BY
SELECT
    c.FullName            AS [Müşteri Adı],
    c.City                AS [Şehir],
    COUNT(o.OrderID)      AS [Sipariş Adedi],
    SUM(o.TotalAmount)    AS [Toplam Ciro]
FROM Customers AS c
INNER JOIN Orders AS o
        ON c.CustomerID = o.CustomerID
GROUP BY c.FullName, c.City
ORDER BY [Toplam Ciro] DESC;
GO


-- SORU 6 : ZAMAN ANALIZI --------------------------------------------------
-- Bugunun tarihine gore, siparislerin uzerinden kac gun gectigini hesaplar.
-- Kullanilanlar: DATEDIFF(), GETDATE()
SELECT
    o.OrderID                            AS [Sipariş No],
    c.FullName                           AS [Müşteri Adı],
    o.OrderDate                          AS [Sipariş Tarihi],
    GETDATE()                            AS [Bugünün Tarihi],
    DATEDIFF(DAY, o.OrderDate, GETDATE()) AS [Geçen Gün Sayısı]
FROM Orders AS o
INNER JOIN Customers AS c
        ON o.CustomerID = c.CustomerID
ORDER BY [Geçen Gün Sayısı] DESC;
GO


-- EK SORU : VERI TUTARLILIK KONTROLU (Subquery ornegi) --------------------
-- Orders.TotalAmount degerinin, OrderDetails uzerinden hesaplanan gercek
-- tutar ile ayni olup olmadigini dogrular. Fark sutunu 0.00 olmalidir.
SELECT
    o.OrderID           AS [Sipariş No],
    o.TotalAmount       AS [Kayıtlı Tutar],
    (SELECT SUM(p.Price * od.Quantity)
     FROM OrderDetails AS od
     INNER JOIN Products AS p ON od.ProductID = p.ProductID
     WHERE od.OrderID = o.OrderID)      AS [Hesaplanan Tutar],
    o.TotalAmount -
    (SELECT SUM(p.Price * od.Quantity)
     FROM OrderDetails AS od
     INNER JOIN Products AS p ON od.ProductID = p.ProductID
     WHERE od.OrderID = o.OrderID)      AS [Fark]
FROM Orders AS o
ORDER BY o.OrderID;
GO


/* ==========================================================================
   BOLUM 4 : ILERI SEVIYE VERI TABANI NESNELERI
   ========================================================================== */

-- 1. VIEW (GORUNUM) OLUSTURMA ---------------------------------------------
-- Surekli uzun JOIN sorgulari yazmamak icin; Musteri Adi, Siparis Tarihi,
-- Urun Adi ve Adet bilgilerini tek bir tablodaymis gibi getiren view.
-- Konu: CREATE VIEW
CREATE VIEW vw_SiparisOzet
AS
SELECT
    c.FullName    AS MusteriAdi,
    o.OrderDate   AS SiparisTarihi,
    p.ProductName AS UrunAdi,
    od.Quantity   AS Adet
FROM Customers AS c
INNER JOIN Orders       AS o  ON c.CustomerID = o.CustomerID
INNER JOIN OrderDetails AS od ON o.OrderID    = od.OrderID
INNER JOIN Products     AS p  ON od.ProductID = p.ProductID;
GO

-- View'in kullanimi: artik tek satirla tum ozet rapor alinabilir.
SELECT * FROM vw_SiparisOzet
ORDER BY SiparisTarihi, MusteriAdi;
GO


-- 2. YEDEKLEME (BACKUP) ----------------------------------------------------
-- NovaStoreDB veri tabaninin C:\Yedek\ klasorune yedegini alan T-SQL komutu.
-- Konu: BACKUP DATABASE
-- NOT: Komutun calisabilmesi icin C:\Yedek\ klasorunun sunucu uzerinde
--      onceden olusturulmus olmasi ve SQL Server servis hesabinin bu
--      klasore yazma yetkisinin bulunmasi gerekir.
BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB.bak'
WITH
    FORMAT,                                   -- Varsa eski yedek dosyasinin uzerine yazar
    INIT,                                     -- Yedek setini sifirlar
    NAME = 'NovaStoreDB - Tam Yedek',          -- Yedegin adi
    STATS = 10;                               -- Ilerlemeyi %10'luk adimlarla raporlar
GO


-- 3. YEDEGIN DOGRULANMASI (opsiyonel kontrol) ------------------------------
-- Alinan yedek dosyasinin icerigini, geri yuklemeden once listeler.
-- RESTORE HEADERONLY FROM DISK = 'C:\Yedek\NovaStoreDB.bak';
-- GO


/* --------------------------------------------------------------------------
   NOT (Calisma Ortami):
   Yukaridaki BACKUP komutu Windows uzerindeki SQL Server icindir ve
   'C:\Yedek\' klasorunun onceden olusturulmus olmasini gerektirir.
   Bu proje Linux tabanli bir SQL Server ornegi uzerinde test edildigi icin,
   yedekleme asagidaki Linux dosya yolu ile calistirilmis ve basariyla
   tamamlanmistir (506 sayfa, 4.1 MB):

   BACKUP DATABASE NovaStoreDB
   TO DISK = '/var/opt/mssql/yedek/NovaStoreDB.bak'
   WITH FORMAT, INIT, NAME = 'NovaStoreDB - Tam Yedek', STATS = 10;

   Iki komut arasindaki tek fark hedef dosya yoludur; T-SQL soz dizimi aynidir.
   -------------------------------------------------------------------------- */
