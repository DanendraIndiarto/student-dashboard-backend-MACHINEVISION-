# Student Dashboard API (Intern Task 1)

Dokumentasi & kontrak REST API untuk **Student Dashboard** dengan prefix `/nendra/dashboard`, dibangun menggunakan **PostgreSQL 16**, **Directus**, dan **Node-RED** di atas container **Docker**.

- **Backend Repository:** [student-dashboard-backend-MACHINEVISION-](https://github.com/DanendraIndiarto/student-dashboard-backend-MACHINEVISION-)
- **Frontend Reference Repository:** [studentDashboard-InternTask1](https://github.com/queennurhafizah/studentDashboard-InternTask1)

## Cara Pakai (Untuk Tim Frontend)
1. Clone repository ini:
   ```bash
   git clone [https://github.com/DanendraIndiarto/student-dashboard-backend-MACHINEVISION-.git](https://github.com/DanendraIndiarto/student-dashboard-backend-MACHINEVISION-.git)
   ```
2. **Pengujian via Swagger UI (Rekomendasi):**
   - Buka `http://localhost:1880/nendra/dashboard/docs` (atau `<base_url>/nendra/dashboard/docs`).
   - Jalankan **`POST /login`** pada grup **`0. Autentikasi`** menggunakan kredensial testing (`admin.fe@smktelkom-mlg.sch.id`) untuk mendapatkan `access_token`.
   - Klik tombol **Authorize** di pojok kanan atas dan tempelkan `access_token` tersebut.
3. **Pengujian via Postman:**
   - Import file `Student Dashboard API (Intern Task 1).postman_collection.json` ke **Postman**.
   - Buka tab **Variables** pada Collection, sesuaikan `base_url` (default `http://localhost:1880`), dan pastikan `api_prefix` bernilai `nendra/dashboard` (tanpa garis miring di depan).
   - Jalankan request **`Login Admin`** pada folder **`0. Autentikasi`** agar variabel `{{auth_token}}` terisi otomatis.

## Arsitektur & Tech Stack
- **Database:** PostgreSQL 16 (penyimpanan data relasional, constraint integritas, & agregasi statistik)
- **Headless CMS & Auth Provider:** Directus (manajemen Data Model, User Directory, autentikasi JWT, & sinkronisasi perubahan password user)
- **API Gateway & Business Logic:** Node-RED (routing HTTP, validasi payload, query SQL, sinkronisasi password ke Directus, Swagger UI, & handler CORS)
- **Containerization:** Docker
- **API Documentation:** OpenAPI 3.0.3 (Swagger UI `/docs`) & Postman Collection v2.1

```text
[ Frontend App ] ──(HTTP / Bearer JWT)──> [ Node-RED (:1880) ] ──(SQL)──> [ PostgreSQL 16 ]
                                                   │                            ▲
                                                   └──(Auth / Users API)──> [ Directus (:8055) ]
```

## Struktur Repository
```text
├── schema.sql                                                      # Skema database PostgreSQL (tabel, index, & seed data)
├── flows.json                                                      # Flow endpoint REST API, Sync Directus, & Swagger UI Node-RED
├── Student Dashboard API (Intern Task 1).postman_collection.json   # Dokumentasi Postman Collection v2.1
└── README.md                                                       # Dokumentasi proyek
```

## Struktur Database

### 1. `app_settings` (Singleton)
Menyimpan informasi profil admin (`admin_name`, `admin_email`, `jabatan`, `nip`, `telepon`) dan informasi sekolah (`school_name`, `academic_year`, `semester`, `npsn`, `email_sekolah`, `telepon_sekolah`) dengan batasan hanya 1 baris data (`id = 1`).

| Kolom | Tipe Data | Constraint | Keterangan |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | `PRIMARY KEY`, `DEFAULT 1`, `CHECK (id = 1)` | ID tunggal konfigurasi |
| `admin_name` | `VARCHAR(100)` | `NOT NULL` | Nama admin pada sapaan dashboard |
| `admin_email` | `VARCHAR(100)` | `NOT NULL` | Email admin |
| `jabatan` | `VARCHAR(100)` | `DEFAULT 'Administrator Sistem'` | Jabatan admin |
| `nip` | `VARCHAR(50)` | `DEFAULT '199001012020121001'` | Nomor Induk Pegawai admin |
| `telepon` | `VARCHAR(30)` | `DEFAULT '081234567890'` | Nomor telepon admin |
| `school_name` | `VARCHAR(150)` | `NOT NULL` | Nama sekolah |
| `academic_year` | `VARCHAR(20)` | `NOT NULL` | Tahun ajaran aktif (contoh: `2026/2027`) |
| `semester` | `VARCHAR(10)` | `NOT NULL`, `CHECK ('Ganjil', 'Genap')` | Semester aktif |
| `npsn` | `VARCHAR(20)` | `DEFAULT '20533803'` | Nomor Pokok Sekolah Nasional |
| `email_sekolah` | `VARCHAR(150)` | `DEFAULT 'info@smktelkom-mlg.sch.id'` | Email resmi sekolah |
| `telepon_sekolah` | `VARCHAR(30)` | `DEFAULT '(0341) 712500'` | Nomor telepon sekolah |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT NOW()` | Waktu pembaruan terakhir |

### 2. `students`
Menyimpan seluruh data siswa beserta constraint keunikan NIS dan index pencarian (`nama`, `kelas`, `status`).

| Kolom | Tipe Data | Constraint | Keterangan |
| :--- | :--- | :--- | :--- |
| `id` | `UUID` | `PRIMARY KEY`, `DEFAULT uuid_generate_v4()` | ID unik siswa |
| `nis` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE` | Nomor Induk Siswa (tidak boleh duplikat) |
| `nama` | `VARCHAR(150)` | `NOT NULL` | Nama lengkap siswa |
| `kelas` | `VARCHAR(30)` | `NOT NULL` | Kelas siswa (contoh: `XII RPL 1`) |
| `jenis_kelamin` | `VARCHAR(15)` | `NOT NULL`, `CHECK ('Laki-laki', 'Perempuan')` | Jenis kelamin siswa |
| `status` | `VARCHAR(15)` | `NOT NULL`, `DEFAULT 'Aktif'`, `CHECK ('Aktif', 'Tidak Aktif')` | Status keaktifan siswa |
| `created_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT NOW()` | Waktu data dibuat |
| `updated_at` | `TIMESTAMPTZ` | `NOT NULL`, `DEFAULT NOW()` | Waktu pembaruan terakhir |

*(Catatan: Kredensial akun pengguna `directus_users` dikelola secara native oleh Directus dan disinkronkan secara otomatis saat password diperbarui melalui `PATCH /settings`).*

## Daftar Endpoint API
Base URL: `http://localhost:1880/nendra/dashboard`

### Dokumentasi Interaktif
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/docs` | Halaman dokumentasi interaktif **Swagger UI (OpenAPI 3.0.3)** untuk pengujian langsung seluruh endpoint. |

### 0. Autentikasi
Endpoint publik (tanpa Bearer Token) untuk memperoleh JWT `access_token` dari Directus.

| Method | Endpoint | Nama Request di Postman | Deskripsi |
| :--- | :--- | :--- | :--- |
| `POST` | `/login` | **Login Admin** | Autentikasi akun admin menggunakan `email` dan `password` Directus, serta otomatis menyimpan `access_token` ke variabel `{{auth_token}}`. |

### 1. Dashboard *(Wajib Bearer Token)*
Endpoint untuk halaman utama Dashboard (sapaan admin, statistik, 5 siswa teratas, dan siswa tidak aktif).

| Method | Endpoint | Nama Request di Postman | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/overview` | **Get Dashboard Overview** | Mengambil sapaan admin (nama, tahun ajaran, semester), 4 kartu statistik, 5 siswa teratas, dan daftar siswa Tidak Aktif. |

### 2. Data Siswa *(Wajib Bearer Token)*
CRUD Data Siswa beserta fitur pencarian (*search*) dan *pagination* (5 atau 10 baris).

| Method | Endpoint | Nama Request di Postman | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/students` | **Get All Students (Search & Pagination)** | Mengambil daftar siswa dengan server-side pagination (`5` atau `10` baris) dan pencarian berdasarkan `nama`, `nis`, `kelas`, atau `jenis_kelamin`. |
| `POST` | `/students` | **Create Student** | Menambahkan data siswa baru (semua field wajib diisi & NIS tidak boleh duplikat; otomatis menyimpan `student_id` ke variabel Postman). |
| `PATCH` | `/students/:id` | **Update Student** | Memperbarui data siswa berdasarkan UUID pada variabel `{{student_id}}`. |
| `DELETE` | `/students/:id` | **Delete Student** | Menghapus data siswa berdasarkan UUID pada variabel `{{student_id}}`. |

### 3. Pengaturan *(Wajib Bearer Token)*
Endpoint untuk membaca dan menyimpan pengaturan informasi admin, sekolah, serta pembaruan password akun Directus.

| Method | Endpoint | Nama Request di Postman | Deskripsi |
| :--- | :--- | :--- | :--- |
| `GET` | `/settings` | **Get Settings** | Mengambil seluruh informasi admin (`admin_name`, `admin_email`, `jabatan`, `nip`, `telepon`) dan informasi sekolah (`school_name`, `academic_year`, `semester`, `npsn`, `emailSekolah`, `teleponSekolah`). |
| `PATCH` | `/settings` | **Update Settings** | Menyimpan perubahan informasi admin & sekolah ke PostgreSQL, serta memperbarui password user ke Directus (`PATCH /users/me`) apabila field `password` diisi. |

## Spesifikasi Request & Response

### 0. `POST /login`
- **Request Body (`application/json`):**

```json
{
  "email": "admin.fe@smktelkom-mlg.sch.id",
  "password": "admin12345"
}
```

- **Response Sukses (`200 OK`):**

```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6...",
    "refresh_token": "a1b2c3d4e5f6...",
    "expires": 900000,
    "user": {
      "id": "8f14e45f-ea9c-4b3a-9c2d-1234567890ab",
      "name": "Admin Frontend",
      "email": "admin.fe@smktelkom-mlg.sch.id"
    }
  }
}
```

- **Response Gagal (`401 Unauthorized`):**

```json
{
  "success": false,
  "message": "Email atau password salah"
}
```

> **Catatan Proteksi Endpoint:** Seluruh endpoint terproteksi wajib menyertakan header `Authorization: Bearer <access_token>`. Jika header kosong, salah format, atau token sudah kedaluwarsa, API akan mengembalikan status **`401 Unauthorized`**.

### 1. `GET /overview`
Mengembalikan ringkasan sapaan admin, 4 kartu statistik, 5 siswa teratas, dan daftar siswa Tidak Aktif (`200 OK`):

```json
{
  "success": true,
  "data": {
    "greeting": {
      "admin_name": "Danendra Indiarto",
      "school_name": "SMK Telkom Malang",
      "academic_year": "2026/2027",
      "semester": "Genap"
    },
    "stats": {
      "total_siswa": 5,
      "siswa_perempuan": 1,
      "siswa_laki_laki": 4,
      "total_kelas": 5
    },
    "top_students": [
      {
        "id": "6e2ea91e-2e4d-4b83-bd7f-e74067a95ba8",
        "nis": "24251002",
        "nama": "Danendra Athallah Indiarto",
        "kelas": "XII RPL 1",
        "jenis_kelamin": "Laki-laki",
        "status": "Aktif"
      },
      {
        "id": "4a6e5b25-164e-4814-9825-1b3049fc86c0",
        "nis": "24251004",
        "nama": "Raka Pratama",
        "kelas": "XII TKJ 1",
        "jenis_kelamin": "Laki-laki",
        "status": "Aktif"
      },
      {
        "id": "0ad897ed-1637-4d2e-893b-e86b8936909d",
        "nis": "24251006",
        "nama": "Budi Santoso",
        "kelas": "XII RPL 2",
        "jenis_kelamin": "Laki-laki",
        "status": "Tidak Aktif"
      },
      {
        "id": "67301e4d-0e35-4c1c-82d0-0dfb643bec0c",
        "nis": "24251001",
        "nama": "Assyafa Dhiya Hayyanudy",
        "kelas": "X RPL 6",
        "jenis_kelamin": "Perempuan",
        "status": "Aktif"
      },
      {
        "id": "b59a0411-e6fd-428c-b097-46a3ab56b286",
        "nis": "24251015",
        "nama": "Qomuna Illahia",
        "kelas": "XII RPL 4",
        "jenis_kelamin": "Laki-laki",
        "status": "Aktif"
      }
    ],
    "inactive_students": [
      {
        "id": "0ad897ed-1637-4d2e-893b-e86b8936909d",
        "nis": "24251006",
        "nama": "Budi Santoso",
        "kelas": "XII RPL 2",
        "jenis_kelamin": "Laki-laki",
        "status": "Tidak Aktif"
      }
    ]
  }
}
```

### 2. `GET /students?page={{page}}&limit={{limit}}&search={{search_query}}`
- **Query Parameters:**
  - `page` *(default: `1`)* — Nomor halaman
  - `limit` *(default: `5`)* — Jumlah baris per halaman: `5` atau `10`
  - `search` *(default: `""`)* — Pencarian berdasarkan nama, NIS, kelas, atau jenis kelamin
- **Response (`200 OK`):**

```json
{
  "success": true,
  "data": [
    {
      "id": "6e2ea91e-2e4d-4b83-bd7f-e74067a95ba8",
      "nis": "24251002",
      "nama": "Danendra Athallah Indiarto",
      "kelas": "XII RPL 1",
      "jenis_kelamin": "Laki-laki",
      "status": "Aktif"
    },
    {
      "id": "4a6e5b25-164e-4814-9825-1b3049fc86c0",
      "nis": "24251004",
      "nama": "Raka Pratama",
      "kelas": "XII TKJ 1",
      "jenis_kelamin": "Laki-laki",
      "status": "Aktif"
    },
    {
      "id": "0ad897ed-1637-4d2e-893b-e86b8936909d",
      "nis": "24251006",
      "nama": "Budi Santoso",
      "kelas": "XII RPL 2",
      "jenis_kelamin": "Laki-laki",
      "status": "Tidak Aktif"
    },
    {
      "id": "67301e4d-0e35-4c1c-82d0-0dfb643bec0c",
      "nis": "24251001",
      "nama": "Assyafa Dhiya Hayyanudy",
      "kelas": "X RPL 6",
      "jenis_kelamin": "Perempuan",
      "status": "Aktif"
    },
    {
      "id": "b59a0411-e6fd-428c-b097-46a3ab56b286",
      "nis": "24251015",
      "nama": "Qomuna Illahia",
      "kelas": "XII RPL 4",
      "jenis_kelamin": "Laki-laki",
      "status": "Aktif"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 5,
    "total_items": 5,
    "total_pages": 1
  }
}
```

### 3. `POST /students`
- **Request Body (`application/json`):**

```json
{
  "nis": "24251015",
  "nama": "Raka Pratama",
  "kelas": "XII RPL 1",
  "jenis_kelamin": "Laki-laki",
  "status": "Aktif"
}
```

- **Response Sukses (`201 Created`):**

```json
{
  "success": true,
  "message": "Data siswa berhasil ditambahkan",
  "data": {
    "id": "b59a0411-e6fd-428c-b097-46a3ab56b286",
    "nis": "24251015",
    "nama": "Raka Pratama",
    "kelas": "XII RPL 1",
    "jenis_kelamin": "Laki-laki",
    "status": "Aktif"
  }
}
```

- **Error Validasi / Duplikat NIS (`400 Bad Request`):**

```json
{
  "success": false,
  "message": "Validasi gagal",
  "errors": {
    "nis": "NIS sudah terdaftar pada siswa lain"
  }
}
```

### 4. `PATCH /students/{{student_id}}`
- **Request Body (`application/json`):**

```json
{
  "nis": "24251015",
  "nama": "Raka Pratama Putra",
  "kelas": "XII RPL 2",
  "jenis_kelamin": "Laki-laki",
  "status": "Tidak Aktif"
}
```

- **Response Sukses (`200 OK`):**

```json
{
  "success": true,
  "message": "Data siswa berhasil diperbarui",
  "data": {
    "id": "b59a0411-e6fd-428c-b097-46a3ab56b286",
    "nis": "24251015",
    "nama": "Raka Pratama Putra",
    "kelas": "XII RPL 2",
    "jenis_kelamin": "Laki-laki",
    "status": "Tidak Aktif"
  }
}
```

### 5. `DELETE /students/{{student_id}}`
- **Response Sukses (`200 OK`):**

```json
{
  "success": true,
  "message": "Data siswa berhasil dihapus"
}
```

### 6. `GET /settings` & `PATCH /settings`
- **Request Body `PATCH` (`application/json`):**
  *(Field `password` bersifat opsional; jika diisi minimal 6 karakter, password akun aktif di Directus akan ikut diperbarui secara otomatis).*

```json
{
  "admin_name": "Danendra Indiarto",
  "admin_email": "danendra@smktelkom-mlg.sch.id",
  "jabatan": "Kepala Tata Usaha",
  "nip": "199001012020121001",
  "telepon": "081234567890",
  "password": "passwordBaru123",
  "school_name": "SMK Telkom Malang",
  "academic_year": "2026/2027",
  "semester": "Genap",
  "npsn": "20533803",
  "emailSekolah": "info@smktelkom-mlg.sch.id",
  "teleponSekolah": "(0341) 712500"
}
```

- **Response Sukses (`200 OK`):**

```json
{
  "success": true,
  "message": "Pengaturan berhasil disimpan",
  "data": {
    "admin_name": "Danendra Indiarto",
    "admin_email": "danendra@smktelkom-mlg.sch.id",
    "jabatan": "Kepala Tata Usaha",
    "nip": "199001012020121001",
    "telepon": "081234567890",
    "school_name": "SMK Telkom Malang",
    "academic_year": "2026/2027",
    "semester": "Genap",
    "npsn": "20533803",
    "email_sekolah": "info@smktelkom-mlg.sch.id",
    "telepon_sekolah": "(0341) 712500",
    "emailSekolah": "info@smktelkom-mlg.sch.id",
    "teleponSekolah": "(0341) 712500"
  }
}
```

## Postman Collection Variables
| Variabel | Default Value | Keterangan |
| :--- | :--- | :--- |
| `base_url` | `http://localhost:1880` | Host & port server Node-RED |
| `api_prefix` | `nendra/dashboard` | Prefix endpoint API (gunakan tanpa `/` di awal agar tidak double slash) |
| `auth_token` | `""` | JWT Bearer Token (otomatis terisi oleh test script saat `Login Admin` sukses `200`) |
| `student_id` | `6e2ea91e-2e4d-4b83-bd7f-e74067a95ba8` | UUID siswa aktif (otomatis diperbarui oleh test script saat `Create Student` sukses `201`) |
| `page` | `1` | Halaman default pagination |
| `limit` | `5` | Jumlah baris default (`5` atau `10`) |
| `search_query` | `""` | Kata kunci pencarian siswa |

## Panduan Setup Backend
1. Pastikan container Docker **PostgreSQL**, **Directus**, dan **Node-RED** aktif (`docker ps`).
2. Jalankan query SQL pada `schema.sql` ke database PostgreSQL.
3. Buka **Directus (`http://localhost:8055`) → Settings → Data Model**, lalu aktifkan tabel `app_settings` (centang **Singleton**) dan `students`.
4. Buat akun user testing di **Directus → User Directory** (misal: `admin.fe@smktelkom-mlg.sch.id`) dengan role **Administrator**.
5. Import `flows.json` ke **Node-RED (`http://localhost:1880`)**, sesuaikan kredensial node PostgreSQL, lalu klik **Deploy**.

---
**Author:** Danendra Athallah Indiarto — Magang Backend Developer MACHINE VISION (SMK Telkom Malang)
