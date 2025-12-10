# Close Deal Veritabanı Şeması

Bu klasörde Close Deal uygulamasının veritabanı şeması için CSV dosyaları bulunmaktadır.

## Dosyalar

### 1. brands.csv
Markalar tablosu - Uygulamada gösterilen markaların listesi.

**Kolonlar:**
- `id` (String, Primary Key): Marka benzersiz kimliği
- `name` (String): Marka adı
- `logoUrl` (String, Nullable): Marka logosu URL'i
- `category` (String): Marka kategorisi (Elektronik, Market, Giyim, vb.)

**Örnek Veriler:**
- Teknosa (Elektronik)
- MediaMarkt (Elektronik)
- Migros (Market)
- CarrefourSA (Market)
- Zara (Giyim)

### 2. stores.csv
Mağazalar tablosu - Her markanın sahip olduğu mağazaların listesi.

**Kolonlar:**
- `id` (String, Primary Key): Mağaza benzersiz kimliği
- `brandId` (String, Foreign Key → brands.id): Hangi markaya ait olduğu
- `name` (String): Mağaza adı
- `latitude` (Double): Enlem koordinatı
- `longitude` (Double): Boylam koordinatı
- `address` (String): Mağaza adresi
- `radius` (Double): Bildirim yarıçapı (metre cinsinden, varsayılan: 100.0)

**İlişkiler:**
- Her mağaza bir markaya aittir (Many-to-One: stores → brands)

### 3. campaigns.csv
Kampanyalar tablosu - Mağazalarda aktif olan kampanyaların listesi.

**Kolonlar:**
- `id` (String, Primary Key): Kampanya benzersiz kimliği
- `brandId` (String, Foreign Key → brands.id): Hangi markaya ait olduğu
- `storeId` (String, Foreign Key → stores.id): Hangi mağazada geçerli olduğu
- `title` (String): Kampanya başlığı
- `description` (String): Kampanya açıklaması
- `discountPercentage` (Double, Nullable): İndirim yüzdesi
- `discountCode` (String, Nullable): İndirim kodu
- `startDate` (DateTime, ISO 8601): Kampanya başlangıç tarihi
- `endDate` (DateTime, ISO 8601): Kampanya bitiş tarihi
- `imageUrl` (String, Nullable): Kampanya görseli URL'i
- `isExclusive` (Boolean): Uygulamaya özel kampanya mı? (varsayılan: false)

**İlişkiler:**
- Her kampanya bir markaya aittir (Many-to-One: campaigns → brands)
- Her kampanya bir mağazaya aittir (Many-to-One: campaigns → stores)

## Veritabanı İlişkileri

```
brands (1) ──< (Many) stores
brands (1) ──< (Many) campaigns
stores (1) ──< (Many) campaigns
```

**Entity Relationship Diagram (ERD):**
```
┌─────────────┐
│   brands    │
├─────────────┤
│ id (PK)     │
│ name        │
│ logoUrl     │
│ category    │
└──────┬──────┘
       │
       │ 1:N
       │
       ├─────────────────┐
       │                 │
       ▼                 ▼
┌─────────────┐   ┌─────────────┐
│   stores    │   │ campaigns   │
├─────────────┤   ├─────────────┤
│ id (PK)     │   │ id (PK)     │
│ brandId(FK) │   │ brandId(FK) │
│ name        │   │ storeId(FK) │
│ latitude    │   │ title       │
│ longitude   │   │ description │
│ address     │   │ discount%   │
│ radius      │   │ discountCode│
└─────────────┘   │ startDate   │
                  │ endDate     │
                  │ imageUrl    │
                  │ isExclusive │
                  └─────────────┘
```

## Veritabanı Oluşturma Önerileri

### SQL (PostgreSQL/MySQL) Örnek Şema

```sql
-- Brands tablosu
CREATE TABLE brands (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    logoUrl TEXT,
    category VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Stores tablosu
CREATE TABLE stores (
    id VARCHAR(50) PRIMARY KEY,
    brandId VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 8) NOT NULL,
    longitude DECIMAL(11, 8) NOT NULL,
    address TEXT NOT NULL,
    radius DECIMAL(10, 2) DEFAULT 100.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (brandId) REFERENCES brands(id) ON DELETE CASCADE,
    INDEX idx_brandId (brandId),
    INDEX idx_location (latitude, longitude)
);

-- Campaigns tablosu
CREATE TABLE campaigns (
    id VARCHAR(50) PRIMARY KEY,
    brandId VARCHAR(50) NOT NULL,
    storeId VARCHAR(50) NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    discountPercentage DECIMAL(5, 2),
    discountCode VARCHAR(50),
    startDate DATETIME NOT NULL,
    endDate DATETIME NOT NULL,
    imageUrl TEXT,
    isExclusive BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (brandId) REFERENCES brands(id) ON DELETE CASCADE,
    FOREIGN KEY (storeId) REFERENCES stores(id) ON DELETE CASCADE,
    INDEX idx_brandId (brandId),
    INDEX idx_storeId (storeId),
    INDEX idx_dates (startDate, endDate),
    INDEX idx_active (startDate, endDate, isExclusive)
);
```

### NoSQL (MongoDB) Örnek Şema

```javascript
// Brands Collection
{
  _id: ObjectId,
  id: "1",
  name: "Teknosa",
  logoUrl: "",
  category: "Elektronik",
  createdAt: ISODate,
  updatedAt: ISODate
}

// Stores Collection
{
  _id: ObjectId,
  id: "1-1",
  brandId: "1",
  name: "Teknosa Kadıköy",
  location: {
    type: "Point",
    coordinates: [29.0200, 40.9900] // [longitude, latitude]
  },
  address: "Kadıköy, İstanbul",
  radius: 100.0,
  createdAt: ISODate,
  updatedAt: ISODate
}

// Campaigns Collection
{
  _id: ObjectId,
  id: "c1",
  brandId: "1",
  storeId: "1-1",
  title: "Telefon ve Tablet İndirimi",
  description: "Tüm telefon ve tabletlerde %20 indirim",
  discountPercentage: 20.0,
  discountCode: "TEKNO20",
  startDate: ISODate,
  endDate: ISODate,
  imageUrl: null,
  isExclusive: true,
  createdAt: ISODate,
  updatedAt: ISODate
}
```

## Notlar

1. **Tarih Formatı:** CSV dosyasında tarihler ISO 8601 formatında (YYYY-MM-DDTHH:mm:ssZ) tutulmuştur.
2. **Koordinatlar:** Latitude ve Longitude değerleri WGS84 formatındadır.
3. **Radius:** Bildirim yarıçapı metre cinsindendir. Varsayılan değer 100 metredir.
4. **isExclusive:** `true` değeri kampanyanın uygulamaya özel olduğunu gösterir.
5. **Nullable Alanlar:** `logoUrl`, `discountPercentage`, `discountCode`, `imageUrl` alanları opsiyoneldir.

## Veri İçe Aktarma

### PostgreSQL
```bash
psql -d close_deal -c "\COPY brands FROM 'brands.csv' DELIMITER ',' CSV HEADER;"
psql -d close_deal -c "\COPY stores FROM 'stores.csv' DELIMITER ',' CSV HEADER;"
psql -d close_deal -c "\COPY campaigns FROM 'campaigns.csv' DELIMITER ',' CSV HEADER;"
```

### MySQL
```sql
LOAD DATA LOCAL INFILE 'brands.csv' INTO TABLE brands FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'stores.csv' INTO TABLE stores FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
LOAD DATA LOCAL INFILE 'campaigns.csv' INTO TABLE campaigns FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;
```

### MongoDB
```javascript
// mongoimport kullanarak
mongoimport --db close_deal --collection brands --type csv --file brands.csv --headerline
mongoimport --db close_deal --collection stores --type csv --file stores.csv --headerline
mongoimport --db close_deal --collection campaigns --type csv --file campaigns.csv --headerline
```

