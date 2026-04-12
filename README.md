Membuat RESTful API Sederhana dengan ElysiaJS (Bun)
=================================================

Disini kita akan membangun RESTful API sederhana menggunakan **Bun** sebagai _runtime_ dan **ElysiaJS** sebagai _framework_\-nya.

1\. Inisialisasi Project
------------------------

Pastikan kita sudah menginstall Bun di sistem kita. Jika belum, silakan kunjungi [bun.sh](https://bun.sh). Setelah terinstall, kita akan membuat projeknya seperti berikut:

**Buat Project Baru** Gunakan perintah _scaffolding_ otomatis dari Elysia untuk menyiapkan struktur awal.


```bash
bun create elysia elysia-backend-api
```

**Masuk ke Direktori & Buka Editor** Masuk ke folder proyek dan buka di VS Code untuk mulai menulis kode.

```bash
cd elysia-backend-api
code .
```

**Jalankan Server** Jalankan server dalam mode pengembangan. Server akan melakukan _auto-reload_ setiap kali kita mengubah kode.

```bash
bun dev
```

Sekarang, akses http://localhost:3000. Jika muncul teks, selamat! Fondasi kita sudah siap.

2\. Merapikan Jalur: Routing Dasar
-----------------------------------

```plaintext
src/
├── routes/ (+)
│   └── index.ts (+)
└── index.ts (Main file)
package.json
```

Bayangkan `index.ts` adalah pintu utama sebuah gedung. Jika semua layanan (resepsionis, kantin, gudang) bertumpuk di pintu utama, suasana akan menjadi kacau. Kita perlu memisahkan jalur-jalur (rute) ke folder khusus agar kode tetap bersih dan mudah dikelola seiring berkembangnya aplikasi.

#### 📁 File: `src/routes/index.ts`

File ini bertindak sebagai Terminal Utama. Kita mengelompokkan semua rute di bawah satu "payung" besar bernama /api.

```typescript
import Elysia from "elysia";

export const apiRoutes = (app: Elysia) =>
    app.group("/api", (group) =>
        group
            .get("", async () => {
                return {
                    message: "Success",
                    success: true
                }
            })
    );
```

#### 📁 File: `/src/index.ts (Main file)`

Sekarang, kita buat `index.ts` menjadi lebih ramping. Tugasnya hanya menyalakan server dan menghubungkannya ke terminal rute yang baru saja dibuat

```typescript
import Elysia from "elysia";
import { apiRoutes } from "./routes";

const app = new Elysia()
    .use(apiRoutes)
    .listen(3000, (server) => {
        console.log(`APPLICATION : Running on http://${server.hostname}:${server.port}`)
    })
```

Sekarang kita bisa membuka aplikasi kita http://localhost:3000/api, jika berhasil kita bisa ke tahap berikutnya.

3\. Modularitas: Membuat Routing Barang
---------------------------------------

```plaintext
src/
├── apps/ (+)
│   └── barang/ (+)
│       └── barang.route.ts (+)
├── routes/
│   └── index.ts
└── index.ts (Main file)
package.json
```

Seiring berkembangnya aplikasi, kita akan memiliki banyak fitur seperti _User_, _Order_, atau _Kategori_. Jika semua rute ditulis dalam satu file, kode akan menjadi sangat panjang dan sulit dibaca. 

Kita akan menggunakan pola **Feature-based Folder Structure** untuk memisahkan setiap fitur ke dalam foldernya masing-masing.

#### 📁 File: `/src/apps/barang/barang.route.ts`

Di file ini, kita hanya fokus pada endpoint yang berkaitan dengan "Barang". Kita menggunakan `.group()` untuk menyatukan semua aksi di bawah satu alamat.


```typescript
import Elysia from "elysia";

export const barangRoute = (app: Elysia) => {
    return app.group("/barang", (group) =>
        group
            .get("/", async () => {
                return {
                    message: "GET Success",
                    success: true
                }
            })
    );
};
```

#### 📁 File: ` /src/routes/index.ts`

Sekarang, terminal rute utama kita hanya bertugas untuk "mengimpor" rute-rute fitur yang ada. Ini membuat file ini tetap ramping meskipun aplikasi kita memiliki puluhan fitur.

```typescript
import Elysia from "elysia";
import { barangRoute } from "../apps/barang/barang.route";

export const apiRoutes = (app: Elysia) =>
    app.group("/api", (group) =>
        group
            .use(barangRoute)
    );
```

Sekarang kita bisa membuka aplikasi kita http://localhost:3000/api/barang, jika berhasil kita bisa ke tahap berikutnya.

4\. Arsitektur Lanjut: Handler, Service & Repository
---------------------------------------

```plaintext
src/
├── apps/
│   └── barang/
│       |── barang.handler.ts (+)
│       |── barang.repository.ts (+)
│       |── barang.route.ts
│       └── barang.service.ts (+)
├── routes/
│   └── index.ts
└── index.ts (Main file)
package.json
```
Pada tahap ini, kita tidak hanya menulis kode, tapi membangun fondasi arsitektur. Kita menggunakan pola **Layered Architecture** untuk memastikan setiap file memiliki satu tugas spesifik *(Single Responsibility Principle)*.

Pola ini mencegah kode menjadi "Spaghetti" (rumit dan saling belit) dengan membaginya menjadi tiga lapisan:

* **Handler**: "Resepsionis" API. Tugasnya menerima permintaan (request) dan memberikan jawaban (response). Ia tidak tahu cara menghitung diskon atau cara mengambil data dari database.


* **Service** : "Otak" Bisnis. Di sinilah logika utama berada (perhitungan, aturan bisnis). Ia menghubungkan Handler dengan Repository.


* **Repository** : "Pustakawan" Data. Satu-satunya lapisan yang boleh berbicara dengan database.

#### 📁 File: `src/apps/barang/barang.repository.ts`

Sebagai "Pustakawan", repository bertanggung jawab menyediakan data. Untuk saat ini, kita menggunakan data statis sebelum menghubungkannya ke database asli.

```typescript
export const barangRepository = {
    getAllBarangRepository: async () => {
        return [
            {
                nama: "barang 1",
                harga: 20000,
                detail: "detail barang 1"
            },
            {
                nama: "barang 2",
                harga: 20000,
                detail: "detail barang 2"
            }
        ]
    },
}
```

#### 📁 File: `src/apps/barang/barang.service.ts`

Sebagai "Otak", service memanggil repository. Di sini kita bisa menambahkan logika tambahan di pengembangan aplikasi kedepannya jika diperlukan.

```typescript
import { barangRepository } from "./barang.repository";

export const barangService = {
    getAllBarangService: async () => {
        const data = await barangRepository.getAllBarangRepository();
        return data
    },
}
```

#### 📁 File: `src/apps/barang/barang.handler.ts`

Sebagai "Resepsionis", handler memastikan format jawaban (response) seragam dan sopan.

```typescript
import { barangService } from "./barang.service";

export const barangHandler = {
    getAllBarangHandler: async () => {
        const data = await barangService.getAllBarangService();
        return {
            success: true,
            data
        }
    },
}
```

#### 📁 File: `src/apps/barang/barang.route.ts`

Sekarang, rute kita menjadi sangat bersih. Ia hanya bertugas memetakan URL ke Handler yang sesuai.

```typescript
import Elysia from "elysia";
import { barangHandler } from "./barang.handler";

export const barangRoute = (app: Elysia) => {
    return app.group("/barang", (group) =>
        group
            .get("/", barangHandler.getAllBarangHandler)
    );
};
```

Sekarang kita bisa membuka aplikasi kita http://localhost:3000/api/barang, jika berhasil kita bisa ke tahap berikutnya.

5\. Koneksi Database Drizzle ORM (MySQL)
---------------------------------------

```plaintext
src/
├── apps/
│   └── barang/
│       |── barang.handler.ts
│       |── barang.route.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/ (+)
│   └── config/ (+)
│       └── database/ (+)
│           └── database.config.ts (+)
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env (+)
drizzle.config.ts (+)
package.json
```

Pada tahap ini, kita akan mengganti data statis dengan database sungguhan. Kita menggunakan Drizzle ORM, sebuah **Object-Relational Mapper** modern yang sangat ringan dan memiliki dukungan TypeScript tingkat tinggi.

Pertama-tama kita harus menginstall dependensi yang membantu aplikasi kita bisa berkomunikasi dengan database yaitu:

```bash
bun add drizzle-orm mysql2
bun add -D drizzle-kit
```

Setelah terinstall, kita akan ke tahap konfigurasi

### A. Konfigurasi Koneksi & Keamanan

#### 📁 File: `.env`

Jangan pernah menulis kredensial database langsung di dalam kode. Gunakan *.env* untuk keamanan, dan karena menyimpan kredensial maka jangan lupa tambahkan *.env* di `.gitignore`

Nama database kita pakai **restful_api_db**, jangan lupa untuk membuat databasenya terlebih dahulu

```plaintext
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASS=
DB_NAME=restful_api_db

PORT=3000
```

#### 📁 File: `/src/config/database/database.config.ts`

Kita menggunakan teknik Connection Pooling agar aplikasi tetap stabil meskipun menangani banyak pengguna secara bersamaan.

```typescript
import { drizzle } from "drizzle-orm/mysql2";
import { createPool } from "mysql2/promise";

const pool = createPool({
    uri: `mysql://${Bun.env.DB_USER}:@${Bun.env.DB_HOST}:${Number(Bun.env.DB_PORT)}/${Bun.env.DB_NAME}`,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

export const db = drizzle(pool);

export const checkDbConnection = async () => {
    try {
        console.log("DATABASE: Checking connection...");
        const connection = await pool.getConnection();
        console.log("DATABASE: Connected successfully!");
        connection.release();
    } catch (error) {
        console.log("DATABASE: connection failed:");
        console.error(error)
        process.exit(1);
    }
};
```

Dalam konfigurasi kita membuat:

**`connectionLimit: 10`** Artinya kita hanya membuka maksimal 10 koneksi sekaligus. Ini jauh lebih efisien daripada membuka koneksi baru setiap kali ada user yang datang

**`waitForConnections: true & queueLimit: 0`** Jika 10 koneksi sedang dipakai, user ke-11 akan mengantre (wait) alih-alih langsung ditolak.

**`drizle(pool)`** Membungkus pool MySQL ke dalam Drizzle. Mulai detik ini, kita tidak perlu lagi menulis perintah SQL manual seperti `SELECT * FROM...`, melainkan bisa menggunakan fungsi Typescript seperti `db.select().from(...)`

**`checkDbConnection`** Memastikan server tidak berjalan "setengah rusak". Lebih baik aplikasi mati di awal daripada memberikan error misterius saat user sedang melakukan transaksi.

**`connection.release()`** Sangat penting! Setelah mencoba koneksi, kita harus mengembalikannya ke "kolam" agar bisa dipakai orang lain. Jika tidak, kolam akan penuh dan server akan macet.

#### 📁 File: `drizzle.config.ts`

Pada file ini kita perlu memberitahukan ke drizzle letak model-model kita berada

```typescript
import { defineConfig } from "drizzle-kit";

export default defineConfig({
    schema: ["./src/apps/**/*.model.ts"],
    out: "./drizzle",
    dialect: "mysql",
    dbCredentials: {
        url: `mysql://${Bun.env.DB_USER}:@${Bun.env.DB_HOST}:${Number(Bun.env.DB_PORT)}/${Bun.env.DB_NAME}`,
    },
});
```

### B. Implementasi Fail Fast & Gracefull Shutdown

#### 📁 File: `/src/index.ts (Main file)`

Kita perbaharui `index.ts` dengan *fail fast* untuk mengecek dulu koneksi databasenya sebelum aplikasi benar-benar berjalan agar jika tidak terjadi error ketika terjadi request data, dan juga kita menambahkan *gracefull shutdown* agar ketika aplikasi dimatikan maka aplikasi akan menyelesaikan request yang ada lalu aplikasi dihentikan, dan juga dalam proses tersebut database juga diputuskan koneksinya

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";

const app = new Elysia()
    .use(apiRoutes)

const shutdown = async () => {
    console.log(`APPLICATION: Graceful shutdown START`)
    
    await app.stop()
    console.log(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    console.log(`DATABASE: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            console.log(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

6\. Implementasi Global Error Handling, Struktur Response, dan CRUD
---------------------------------------
```plaintext
src/
├── apps/
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts (+)
│       |── barang.route.ts
│       |── barang.schema.ts (+)
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   └── database/
│   |       └── database.config.ts
│   |── errors/ (+)
│   |   └── app.error.ts (+)
│   |── middlewares/ (+)
│   |   └── error.middleware.ts (+)
│   └── utils/ (+)
│       └── response.util.ts (+)
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

Pada tahap ini, kita akan membangun fungsi Tambah, Baca, Edit, dan Hapus (CRUD). Selain itu, kita akan membangun Sistem Keamanan Error agar jika terjadi kegagalan sistem, pengguna tetap mendapatkan respon yang rapi dan seragam, bukan pesan teknis yang membingungkan.

### A. Strukturisasi Response

#### 📁 File: `/src/common/utils/response.util.ts`

Tunjuannya untuk Strukturisasi response API. Jangan biarkan format respon berbeda-beda di setiap file agar tim Frontend kita tidak pusing.

```typescript
export const ApiResponseUtil = {
    success: <T>({ data, message = "Request success" }: { data?: T, message?: string }) => ({
        success: true,
        message,
        data
    }),

    error: ({ message = "An error occurred", code, details }: { message?: string, code: string, details?: any }) => ({
        success: false,
        code,
        message,
        details
    })
};
```

### B. Implementasi Error Handler

#### 📁 File: `/src/common/errors/app.error.ts`

Kita membuat "Kamus Error" sendiri. Dengan ini, kita bisa membedakan mana kesalahan user (salah input) dan mana kesalahan server.

```typescript
export class AppError extends Error {
    constructor(
        public statusCode: number,
        public message: string,
        public code: string
    ) {
        super(message);
        this.name = 'AppError';
    }
}

export class NotFoundError extends AppError {
    constructor(message = "Not found") {
        super(404, message, "NOT_FOUND");
    }
}

export class BadRequestError extends AppError {
    constructor(message = "Invalid request data") {
        super(400, message, "BAD_REQUEST");
    }
}
```

#### 📁 File: `/src/common/middlwware/error.middleware.ts`

Sebagai "Jaring Pengaman" dari setiap error yang terjadi di aplikasi kita akan ditangkap di sini sebelum sampai ke user.

```typescript
import { Elysia } from "elysia";
import { AppError } from "../errors/app.error";
import { ApiResponseUtil } from "../utils/response.util";

export const errorMiddleware = (app: Elysia) =>
    app
        .onError(({ error, set, code }: any) => {

            if (error instanceof AppError) {
                set.status = error.statusCode;
                return ApiResponseUtil.error({
                    message: error.message,
                    code: error.code
                })
            }

            if (code === 'VALIDATION') {
                set.status = 422;

                const formattedErrors = error.all.map((err: any) => {
                    const cleanField = err.path
                        .replace(/^\//, '')
                        .replace(/\/(\d+)/g, '[$1]')
                        .replace(/\//g, '.');

                    return {
                        field: cleanField || 'root',
                        message: err.message
                    };
                });

                return ApiResponseUtil.error({
                    code: "VALIDATION",
                    message: "Invalid Request",
                    details: formattedErrors
                })
            }

            set.status = 500;
            return ApiResponseUtil.error({
                code: "INTERNAL_SERVER_ERROR",
                message: "Internal Server Error"
            })
        });
```

#### 📁 File: `/src/index.ts (Main file)`

Kita akan mengimplementasikan error middleware pada file utama.

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";

const app = new Elysia()
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    console.log(`APPLICATION: Graceful shutdown START`)
    
    await app.stop()
    console.log(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    console.log(`DATABASE: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            console.log(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

### B. Implementasi Logika Bisnis (CRUD)

Langkah selanjutnya adalah mendefinisikan struktur tabel.

#### 📁 File: `/src/apps/barang/barang.model.ts`

Pada file ini kita akan membuat table **barang_tab** pada database kita

```typescript
import { mysqlTable, varchar, decimal, text, int } from "drizzle-orm/mysql-core";

export const barangTable = mysqlTable("barang_tab", {
    id: int("id").autoincrement().primaryKey(),
    uuid: varchar("uuid", { length: 36 }).$default(() => crypto.randomUUID()),
    nama: varchar("nama", { length: 255 }).notNull(),
    harga: decimal("harga", { precision: 12, scale: 2 }).notNull(),
    detail: text("detail")
});
```
#### 📁 File: `/src/apps/barang/barang.repository.ts`

Pada tahap ini kita akan melakukan eksekusi data barang langsung dari database. berikut langkah-langkahnya.

```typescript
import { barangTable } from "./barang.model";
import { db } from "../../common/config/database/database.config";
import { eq, InferInsertModel } from "drizzle-orm";

export const barangRepository = {
    getAllBarangRepository: async () => {
        return await db.select().from(barangTable);
    },
    getBarangByUuidRepository: async (uuid: string) => {
        const [data] = await db.select().from(barangTable).where(eq(barangTable.uuid, uuid)).limit(1)
        return data
    },
    createBarangRepository: async (data: InferInsertModel<typeof barangTable>) => {
        const created = await db.insert(barangTable).values({
            ...data
        })
        return created
    },
    updateBarangRepository: async (uuid: string, data: InferInsertModel<typeof barangTable>) => {
        const updated = await db.update(barangTable).set({
            ...data
        }).where(eq(barangTable.uuid, uuid))
        return updated
    },
    deleteBarangRepository: async (uuid: string) => {
        const deleted = await db.delete(barangTable).where(eq(barangTable.uuid, uuid))
        return deleted
    },
}
```

#### 📁 File: `/src/apps/barang/barang.service.ts`

Kita perbaharui servicenya untuk CRUDnya dengan mengimplemetasikan Error handler yang sudah kita buat tadi ketika data NotFound dan BadRequest

```typescript
import { BadRequestError, NotFoundError } from "../../common/errors/app.error";
import { barangRepository } from "./barang.repository";

export const barangService = {
    getAllBarangService: async () => {
        const data = await barangRepository.getAllBarangRepository()
        return data
    },
    getBarangByUuidService: async (uuid: string) => {
        const data = await barangRepository.getBarangByUuidRepository(uuid)

        if (!data) {
            throw new NotFoundError
        }

        return data
    },
    createBarangService: async (data: any) => {
        const uuid = crypto.randomUUID()
        data.uuid = uuid

        const created = await barangRepository.createBarangRepository(data)

        if (!created || created[0].affectedRows == 0) {
            throw new BadRequestError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    updateBarangService: async (uuid: string, data: any) => {
        const updated = await barangRepository.updateBarangRepository(uuid, data)

        if (!updated || updated[0].affectedRows == 0) {
            throw new NotFoundError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    deleteBarangService: async (uuid: string) => {
        const deleted = await barangRepository.deleteBarangRepository(uuid)

        if (!deleted || deleted[0].affectedRows == 0) {
            throw new NotFoundError
        }
    }
}
```

#### 📁 File: `/src/apps/barang/barang.handler.ts`

Disini kita perbaharui handlernya dengan mengambil data pada service dan mengimplemetasikan ApiResponseUtil agar setiap response ke client selalu seragam

```typescript
import { ApiResponseUtil } from "../../common/utils/response.util";
import { barangService } from "./barang.service";

export const barangHandler = {
    getAllBarangHandler: async () => {
        const data = await barangService.getAllBarangService()
        return ApiResponseUtil.success({
            data,
            message: "Get All Data Success"
        })
    },
    getBarangByUuidHandler: async ({ params }: any) => {
        const data = await barangService.getBarangByUuidService(params.uuid)
        return ApiResponseUtil.success({
            data,
            message: "Get Data Success"
        })
    },
    createBarangHandler: async ({ body, set }: any) => {
        const created = await barangService.createBarangService(body)
        set.status = 201
        return ApiResponseUtil.success({
            data: created,
            message: "Create Data Success"
        })
    },
    updateBarangHandler: async ({ body, params, set }: any) => {
        const updated = await barangService.updateBarangService(params.uuid, body)
        return ApiResponseUtil.success({
            data: updated,
            message: "Update Data Success"
        })
    },
    deleteBarangHandler: async ({ params, set }: any) => {
        await barangService.deleteBarangService(params.uuid)
        set.status = 204
    }
}
```

#### 📁 File: `/src/apps/barang/barang.schema.ts`

**BarangBodySchema** akan menjadi object validasi menggunakan t.Object (TypeBox) untuk memastikan user tidak mengirim data sembarangan (misalnya nama barang kosong atau harga minus).

```typescript
import { t } from "elysia";

export const BarangBodySchema = t.Object({
    nama: t.String({
        maxLength: 255,
        minLength: 1,
        examples: ["Barang"]
    }),
    harga: t.Number({
        minimum: 1,
        examples: [1000]
    }),
    detail: t.String({
        maxLength: 255,
        minLength: 1,
        examples: ["Barang Detail"]
    })
})
```

#### 📁 File: `/src/apps/barang/barang.route.ts`

Disini kita perbaharui validasi body pada POST dan PUT untuk payloadnya dengan BarangBodySchema.

```typescript
import { barangHandler } from "./barang.handler";
import Elysia from "elysia";
import { BarangBodySchema } from "./barang.schema";

export const barangRoute = (app: Elysia) => {
    return app.group("/barang", (group) =>
        group
            .get("/", barangHandler.getAllBarangHandler)
            .get("/:uuid", barangHandler.getBarangByUuidHandler)
            .post("/", barangHandler.createBarangHandler, {
                body: BarangBodySchema
            })
            .put("/:uuid", barangHandler.updateBarangHandler, {
                body: BarangBodySchema
            })
            .delete("/:uuid", barangHandler.deleteBarangHandler)
    );
};
```

### C. Menjalankan Migrasi

#### 📁 File: `package.json`

Tambahkan skrip berikut pada `package.json` untuk memudahkan manajemen database:

Sekarang, sinkronkan kode kita dengan database asli melalui terminal:
1. Generate: Membuat file rencana migrasi (SQL).
2. Migrate: Menerapkan perubahan ke database MySQL.

```json
"scripts": {
  "dev": "bun run --watch src/index.ts",
  "db:generate": "drizzle-kit generate",
  "db:migrate": "drizzle-kit migrate",
  "db:studio": "drizzle-kit studio"
}
```

Lalu jalankan perintah ini untuk membuat migrasi database

```bash
bun db:generate
bun db:migrate
```

Setelah perintah dijalankan maka ada ada table barang_tab pada database.

7\. Implementasi Dokumentasi Swagger
---------------------------------------
Dengan Swagger, kita tidak perlu lagi menggunakan alat luar seperti Postman hanya untuk sekadar mencoba API. ElysiaJS memiliki integrasi Swagger yang sangat hebat dengan membaca BarangSchema kita dan membuat dokumentasi interaktif secara otomatis.

Pertama-tama kita perlu menginstall swagger

```bash
bun add @elysiajs/swagger
```

Setelah terinstall tambahkan file baru


```plaintext
src/
├── apps/
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   └── database/
│   |       └── database.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   └── error.middleware.ts
│   |── schemas/ (+)
│   |   └── response.schema.ts (+)
│   └── utils/
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

#### 📁 File: `/src/common/schemas/response.schema.ts`

Kita akan mendefinisikan **Stkitar Kontrak Respon (Output Contract)**. File ini memastikan bahwa setiap data yang keluar dari server selalu dibungkus dalam struktur yang konsisten, sekaligus memvalidasi bahwa server tidak mengirimkan data yang menyimpang dari aturan.

```typescript
import { t } from "elysia";

export const BaseResponseSchema = (data: any) => t.Object({
    success: t.Boolean(),
    message: t.String(),
    data: data
});
```

#### 📁 File: `/src/apps/barang/barang.schema.ts`

Di sini kita menambahkan **BarangResponseSchema**. Selain untuk Swagger, ini berfungsi sebagai **Data Masking**—memastikan hanya kolom yang diizinkan yang terkirim ke publik (menyembunyikan kolom sensitif seperti ID internal).

```typescript
import { t } from "elysia";

export const BarangBodySchema = t.Object({
    nama: t.String({
        maxLength: 255,
        minLength: 1,
        examples: ["Barang"]
    }),
    harga: t.Number({
        minimum: 1,
        examples: [1000]
    }),
    detail: t.String({
        maxLength: 255,
        minLength: 1,
        examples: ["Barang Detail"]
    })
})

export const BarangResponseSchema = t.Object({
    uuid: t.String({ format: 'uuid' }),
    nama: t.String(),
    harga: t.Numeric(),
    detail: t.String(),
});
```

#### 📁 File: `/src/apps/barang/barang.route.ts`

Menghubungkan Handler dengan Dokumentasi. Kita menggunakan properti detail untuk memberikan narasi dan response untuk mengunci kontrak data.

```typescript
import { BaseResponseSchema } from "../../common/schemas/response.schema";
import Elysia, { t } from "elysia";
import { barangHandler } from "./barang.handler";
import { BarangBodySchema, BarangResponseSchema } from "./barang.schema";

export const barangRoute = (app: Elysia) => {
    return app
        .group("/barang", (group) =>
            group
                .get("/", barangHandler.getAllBarangHandler, {
                    detail: {
                        tags: ["Barang"],
                        summary: "Get All Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(t.Array(BarangResponseSchema))
                    }
                })
                .get("/:uuid", barangHandler.getBarangByUuidHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Get Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .post("/", barangHandler.createBarangHandler, {
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Create Data Barang"
                    },
                    response: {
                        201: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .put("/:uuid", barangHandler.updateBarangHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Update Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .delete("/:uuid", barangHandler.deleteBarangHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Delete Data Barang"
                    }
                })
        );
};
```

#### 📁 File: `/src/index.ts (Main file)`

Memasang Swagger di gerbang utama aplikasi agar dapat diakses melalui browser.

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";

const app = new Elysia()
    .use(swagger({ 
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            }
        }
    }))
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    console.log(`APPLICATION: Graceful shutdown START`)
    
    await app.stop()
    console.log(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    console.log(`DATABASE: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            console.log(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

Sekarang kita bisa membuka aplikasi kita http://localhost:3000/docs, jika berhasil kita bisa ke tahap berikutnya.

8\. Implementasi logging dengan pino
---------------------------------------
Langkah berikutnya adalah membuat log dengan pino agar saat debugging jadi lebih mudah jika terjadi error yang tidak kita inginkan. log juga berfungsi sebagai tracking data dan service pada aplikasi kita. pertama - tama kita perlu menginstall pino, pino-pretty, dan pino roll

```bash
bun add pino pino-pretty pino-roll
```

Setelah terinstall kita lakukan konfigurasi log nya, dengan menambahkan file seperti berikut

```plaintext
src/
├── apps/
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── database/
│   |   |   └── database.config.ts
│   |   └── logging/ (+)
│   |       └── logging.config.ts (+)
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── error.middleware.ts
│   |   └── logging.middleware.ts (+)
│   |── schemas/
│   |   └── response.schema.ts
│   |── interfaces/ (+)
│   |   └── context.interface.ts (+)
│   └── utils/
│       |── app.util.ts (+)
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```


#### 📁 File: `/src/common/utils/app.util.ts`

Dalam logging ada beberapa konfigurasi yang memerlukan pengecekan apakah aplikasi dalam mode development/production, disinilah kita membuat fungsi pengecekan yang dapat dipanggil terus menerus jika diperlukan

```typescript
export const AppUtil = {
    checkProductionType: () => {
        return Bun.env.NODE_ENV === 'production';
    }
}
```
#### 📁 File: `/src/common/config/logging/logging.config.ts`

Disini kita akan konfigurasi loggingnya, terdiri dari 2 tipe, yaitu pretty untuk tampil di console, dan roll untuk generate ke file, disini juga terdapat setingan jika ada data yang di log dengan key password maka akan langsung di sensor dengan [REDACTED] agar value dari password tidak tercatat.

```typescript
import pino from 'pino';
import { AppUtil } from '../../utils/app.util';

const transport = pino.transport({
    targets: [
        {
            target: 'pino-pretty',
            level: 'debug',
            options: {
                colorize: true,
                ignore: 'pid,hostname',
                translateTime: 'SYS:yyyy-mm-dd HH:MM:ss.mm',
            }
        },
        {
            target: 'pino-roll',
            level: 'info',
            options: {
                file: './logs/app/app',
                extension: '.log',
                frequency: 'daily',
                mkdir: true,
                dateFormat: 'yyyy-MM-dd',
                size: '20m',
                limit: {
                    count: 90
                }
            }
        }
    ]
});

export const appLogger = pino(
    {
        level: AppUtil.checkProductionType() ? 'info' : 'debug',
        timestamp: pino.stdTimeFunctions.isoTime,
        redact: {
            paths: [
                'password', 
                'data.password', 
                '*.password'
            ],
            censor: '[REDACTED]'
        },
    },
    transport
);
```

#### 📁 File: `/src/common/interfaces/context.interface.ts`

Pada setiap request kita akan menyimpan beberapa data penting, untuk data tersebut mudah diakses maka kita akan membuat typesnya

```typescript
export interface RequestMeta {
    log: any;
    userAgent: string;
    ipAddress: string;
    requestId: string;
    logPath: string;
    logMethod: string;
    startTime: number;
}
```

#### 📁 File: `/src/common/middlewares/logging.middleware.ts`

Disini kita membuat middlewarenya agar bisa dipakai di semua handler dan service, dibuatkan di dalam derive agar setiap request id dapat dicatat jika response masuk

```typescript
import Elysia from "elysia"
import { appLogger } from "../config/logging/logging.config"
import { RequestMeta } from "../interfaces/context.interface"

export const logMiddleware = (app: Elysia) => app
    .decorate("appLogger", appLogger)
    .derive({ as: 'global' }, ({ request, server, set, appLogger }) => {
        const clientRequestId = request.headers.get('x-request-id')

        const requestId = clientRequestId && clientRequestId.length < 50 ? clientRequestId : crypto.randomUUID()
        const ipAddress = server?.requestIP(request)?.address || 'unknown';
        const userAgent = request.headers.get('user-agent') || 'unknown';

        set.headers['x-request-id'] = requestId

        const { pathname } = new URL(request.url)

        return {
            meta: {
                requestId,
                log: appLogger.child({ requestId }),
                userAgent,
                ipAddress,
                logPath: pathname,
                logMethod: request.method,
                startTime: performance.now()
            } as RequestMeta
        };

    })
    .onAfterResponse({ as: 'global' }, ({ set, meta }) => {
        if (meta) {
            const duration = (performance.now() - meta.startTime).toFixed(2)
            if (set.status as number < 400) {
                meta.log.info(`HTTP ${meta.logMethod} ${meta.logPath} - ${set.status} (${duration}ms)`)
            }
        }
    })
```

#### 📁 File: `/src/common/middlewares/error.middleware.ts`

Disini kita membuat log untuk error handler.

```typescript
import { Elysia } from "elysia";
import { AppError } from "../errors/app.error";
import { ApiResponseUtil } from "../utils/response.util";
import { AppUtil } from "../utils/app.util";

export const errorMiddleware = (app: Elysia) =>
    app
        .onError(({ error, set, code, meta }: any) => {

            if (code !== "VALIDATION") {
                meta.log.error({
                    code,
                    message: error instanceof Error ? error.message : String(error),
                    stack: error instanceof Error && AppUtil.checkProductionType() ? undefined : error.stack,
                    path: `HTTP ${meta.logMethod} ${meta.logPath}`
                }, "GLOBAL_ERROR_HANDLER");
            }
        
            if (error instanceof AppError) {
                set.status = error.statusCode;
                return ApiResponseUtil.error({
                    message: error.message,
                    code: error.code
                })
            }

            if (code === 'VALIDATION') {
                set.status = 422;

                const formattedErrors = error.all.map((err: any) => {
                    const cleanField = err.path
                        .replace(/^\//, '')
                        .replace(/\/(\d+)/g, '[$1]')
                        .replace(/\//g, '.');

                    return {
                        field: cleanField || 'root',
                        message: err.message
                    };
                });

                return ApiResponseUtil.error({
                    code: "VALIDATION",
                    message: "Invalid Request",
                    details: formattedErrors
                })
            }

            set.status = 500;
            return ApiResponseUtil.error({
                code: "INTERNAL_SERVER_ERROR",
                message: "Internal Server Error"
            })
        });
```

#### 📁 File: `/src/common/config/database/database.config.ts`

Kita juga tambahkan log untuk database

```typescript
import { drizzle } from "drizzle-orm/mysql2";
import { createPool } from "mysql2/promise";
import { appLogger } from "../logging/logging.config";

const pool = createPool({
    uri: `mysql://${Bun.env.DB_USER}:@${Bun.env.DB_HOST}:${Number(Bun.env.DB_PORT)}/${Bun.env.DB_NAME}`,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

export const db = drizzle(pool);

export const checkDbConnection = async () => {
    try {
        appLogger.info("DATABASE: Checking connection...")
        const connection = await pool.getConnection();
        appLogger.info("DATABASE: Connected successfully!");
        connection.release();
    } catch (error) {
        appLogger.info("DATABASE: connection failed:");
        appLogger.error(error)
        process.exit(1);
    }
};
```

#### 📁 File: `/src/index.ts (Main file)`

Daftarkan pino di index.ts (Main file)

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { appLogger } from "./common/config/logging/logging.config";
import { logMiddleware } from "./common/middlewares/logging.middleware";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";

const app = new Elysia()
    .use(swagger({
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            }
        }
    }))
    .use(logMiddleware)
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    appLogger.info(`APPLICATION: Graceful shutdown START`)
    
    await app.stop()
    appLogger.info(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    appLogger.info(`DATABASE: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            appLogger.info(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

#### 📁 File: `/src/apps/barang/barang.handler.ts`

Disini kita akan mengiplementasikan log pada handler

```typescript
import { ApiResponseUtil } from "../../common/utils/response.util";
import { barangService } from "./barang.service";

export const barangHandler = {
    getAllBarangHandler: async ({ meta }: any) => {
        meta.log.info("HANDLER: barangHandler.getAllBarangHandler hit")
        const data = await barangService.getAllBarangService(meta)

        return ApiResponseUtil.success({
            message: "Get All Data Success",
            data
        })
    },
    getBarangByUuidHandler: async ({ params, meta }: any) => {
        meta.log.info("HANDLER: barangHandler.getBarangByUuidHandler hit")
        const data = await barangService.getBarangByUuidService(params.uuid, meta);

        return ApiResponseUtil.success({
            message: "Get Data Success",
            data
        })
    },
    createBarangHandler: async ({ body, meta, set }: any) => {
        meta.log.info("HANDLER: barangHandler.createBarangHandler hit")
        const created = await barangService.createBarangService(body, meta)
        set.status = 201

        return ApiResponseUtil.success({
            message: "Create Data Success",
            data: created
        })
    },
    updateBarangHandler: async ({ params, body, meta, set }: any) => {
        meta.log.info("HANDLER: barangHandler.updateBarangHandler hit")
        const updated = await barangService.updateBarangService(params.uuid, body, meta)
        set.status = 200

        return ApiResponseUtil.success({
            message: "Update Data Success",
            data: updated
        })
    },
    deleteBarangHandler: async ({ params, meta, set }: any) => {
        meta.log.info("HANDLER: barangHandler.deleteBarangHandler hit")
        await barangService.deleteBarangService(params.uuid, meta)
        set.status = 204
    }
}
```


#### 📁 File: `/src/apps/barang/barang.service.ts`

```typescript
import { BadRequestError, NotFoundError } from "../../common/errors/app.error";
import { RequestMeta } from "../../common/interfaces/context.interface";
import { barangRepository } from "./barang.repository";

export const barangService = {
    getAllBarangService: async (meta: RequestMeta) => {
        meta.log.info("SERVICE: barangService.getAllBarangService called")
        const data = await barangRepository.getAllBarangRepository()
        return data
    },
    getBarangByUuidService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info(uuid, "SERVICE: barangService.getBarangByUuidService called")
        const data = await barangRepository.getBarangByUuidRepository(uuid)

        if (!data) {
            throw new NotFoundError
        }

        return data
    },
    createBarangService: async (data: any, meta: RequestMeta) => {
        meta.log.info(data, "SERVICE: barangService.createBarangService called")
        const uuid = crypto.randomUUID()
        data.uuid = uuid

        const created = await barangRepository.createBarangRepository(data)

        if (!created || created[0].affectedRows == 0) {
            throw new BadRequestError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    updateBarangService: async (uuid: string, data: any, meta: RequestMeta) => {
        meta.log.info({ uuid, data }, "SERVICE: barangService.updateBarangService called")
        const updated = await barangRepository.updateBarangRepository(uuid, data)

        if (!updated || updated[0].affectedRows == 0) {
            throw new NotFoundError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    deleteBarangService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info({ uuid }, "SERVICE: barangService.deleteBarangService called")
        const deleted = await barangRepository.deleteBarangRepository(uuid)

        if (!deleted || deleted[0].affectedRows == 0) {
            throw new NotFoundError
        }
    }
}
```

9\. Menambahkan User, Role & JWT
---------------------------------------
Keamanan adalah fondasi utama dari API profesional. Kita akan menggunakan JSON Web Token (JWT) dengan strategi `Dual-Token (Access & Refresh Token)`. Access Token digunakan untuk otorisasi cepat, sementara Refresh Token (disimpan di HttpOnly Cookie) digunakan untuk menjaga sesi pengguna tetap aman tanpa perlu login ulang berkali-kali.

```bash
bun add @elysiajs/jwt
```

Kita perlu menambahkan beberapa file untuk menambahkan jwt dan auth

```plaintext
src/
├── apps/
│   |── auth/ (+)
│   |   |── role/ (+)
│   |   |   └── role.model.ts (+)
│   |   |── token/ (+)
│   |   |   |── token.model.ts (+)
│   |   |   └── token.repository.ts (+)
│   |   |── user/ (+)
│   |   |   |── user.handler.ts (+)
│   |   |   |── user.model.ts (+)
│   |   |   |── user.repository.ts (+)
│   |   |   |── user.route.ts (+)
│   |   |   |── user.schema.ts (+)
│   |   |   └── user.service.ts (+)
│   |   └── user-role/ (+)
│   |       |── user-role.model.ts (+)
│   |       └── user-role.repository.ts (+)
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/ (+)
│   |   |   └── jwt.config.ts (+)
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts (+)
│   |   └── logging/
│   |       └── logging.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts (+)
│   |   |── error.middleware.ts
│   |   └── logging.middleware.ts
│   |── schemas/
│   |   └── response.schema.ts
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

#### 📁 File: `.env`

Kita perlu menambahkan secret untuk JWT

```env
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASS=
DB_NAME=restful_api_db

JWT_ACCESS_TOKEN_SECRET=a-string-secret-at-least-256-bits-long
JWT_REFRESH_TOKEN_SECRET=a-string-secret-at-least-256-bits-long

PORT=3000
```

#### 📁 File: `/src/common/errors/app.error.ts`

Untuk authentikasi kita perlu menambahkan error UnauthorizedError

```typescript
export class AppError extends Error {
    constructor(
        public statusCode: number,
        public message: string,
        public code: string
    ) {
        super(message);
        this.name = 'AppError';
    }
}

export class NotFoundError extends AppError {
    constructor(message = "Not found") {
        super(404, message, "NOT_FOUND");
    }
}

export class BadRequestError extends AppError {
    constructor(message = "Invalid request data") {
        super(400, message, "BAD_REQUEST");
    }
}

export class UnauthorizedError extends AppError {
    constructor(message = "Unauthorized") {
        super(401, message, "UNAUTHORIZED");
    }
}
```

#### 📁 File: `/src/common/config/auth/jwt.config.ts`

Kita memisahkan tanggung jawab token:

**Access Token**: Masa berlaku singkat (15 menit), dikirim via Header Authorization.

**Refresh Token**: Masa berlaku lama (7 hari), disimpan di database dan dikirim via Cookie untuk keamanan maksimal terhadap serangan XSS.

```typescript
import jwt from "@elysiajs/jwt";
import Elysia from "elysia";

export const accessTokenConfig = jwt({
    name: "accessTokenConfig",
    secret: Bun.env.JWT_ACCESS_TOKEN_SECRET || 'secret-key',
    exp: '15m'
})

export const refreshTokenConfig = jwt({
    name: "refreshTokenConfig",
    secret: Bun.env.JWT_REFRESH_TOKEN_SECRET || 'secret-key',
    exp: '7d'
})

export const jwtPlugin = (app: Elysia) =>
    app
        .use(accessTokenConfig)
        .use(refreshTokenConfig)
```

#### 📁 File: `/src/common/middlewares/jwt.middleware.ts`

Bertugas sebagai "Satpam". Kita memeriksa setiap request yang masuk, memverifikasi token, dan menempelkan identitas user ke dalam meta request.

```typescript
import Elysia from "elysia";
import { UnauthorizedError } from "../errors/app.error";

export const jwtMiddleware = (app: Elysia) =>
    app
        .derive(async ({ accessTokenConfig, request, meta }: any) => {
            const auth = request.headers.get("authorization")

            if (!auth?.startsWith("Bearer ")) throw new UnauthorizedError

            const token = auth.slice(7)
            const payload = await accessTokenConfig.verify(token)

            if (!payload) throw new UnauthorizedError

            meta.userUuid = payload.sub
            meta.log = meta.log.child({ user: payload.sub })

            return {
                meta
            }
        })
```

#### 📁 File: `/src/apps/auth/role/role.model.ts`

Disini kita akan membuat tabel untuk role

```typescript
import { mysqlTable, varchar } from "drizzle-orm/mysql-core";

export const roleTable = mysqlTable("role_tab", {
    uuid: varchar("uuid", { length: 36 }).primaryKey(),
    nama: varchar("nama", { length: 255 }).notNull()
})
```

#### 📁 File: `/src/apps/auth/user/user.model.ts`

Disini kita akan membuat tabel untuk user

```typescript
import { mysqlTable, varchar } from "drizzle-orm/mysql-core";

export const userTable = mysqlTable("user_tab", {
    uuid: varchar("uuid", { length: 36 }).primaryKey(),
    nama: varchar("nama", { length: 255 }).notNull(),
    username: varchar("username", { length: 50 }).notNull(),
    password: varchar("password", { length: 255 }).notNull()
})
```

#### 📁 File: `/src/apps/auth/token/token.model.ts`

Disini kita akan membuat tabel untuk token

```typescript
import { mysqlTable, text, timestamp, varchar } from "drizzle-orm/mysql-core";
import { userTable } from "../user/user.model";
import { sql } from "drizzle-orm";

export const tokenTable = mysqlTable("token_tab", {
    userUuid: varchar("user_uuid", { length: 36 }).references(() => userTable.uuid).notNull().unique(),
    refreshToken: text("refresh_token").notNull(),
    createdAt: timestamp("created_at").notNull().default(sql`CURRENT_TIMESTAMP`),
    expiresAt: timestamp("expires_at").notNull()
})
```

#### 📁 File: `/src/apps/auth/token/token.repository.ts`

```typescript
import { eq, InferInsertModel } from "drizzle-orm";
import { tokenTable } from "./token.model";
import { db } from "../../../common/config/database/database.config";

export const tokenRepository = {
    createUserTokenRepository: async (data: InferInsertModel<typeof tokenTable>) => {
        return await db
            .insert(tokenTable)
            .values(data)
            .onDuplicateKeyUpdate({
                set: data
            })
    },
    getUserTokenByRefreshTokenRepository: async (refreshToken: string) => {
        const [token] = await db
            .select()
            .from(tokenTable)
            .where(eq(tokenTable.refreshToken, refreshToken))
        return token
    },
    deleteUserTokenByUserUuidRepository: async (userUuid: string) => {
        await db.delete(tokenTable).where(eq(tokenTable.userUuid, userUuid))
    }
}
```
#### 📁 File: `/src/apps/auth/user-role/user-role.model.ts`

```typescript
import { mysqlTable, varchar } from "drizzle-orm/mysql-core";
import { userTable } from "../user/user.model";
import { roleTable } from "../role/role.model";

export const userRoleTable = mysqlTable("user_role_tab", {
    uuid: varchar("uuid", { length: 36 }).primaryKey(),
    userUuid: varchar("user_uuid", { length: 36 }).references(() => userTable.uuid),
    roleUuid: varchar("role_uuid", { length: 36 }).references(() => roleTable.uuid)
})
```


#### 📁 File: /src/apps/auth/user-role/user-role.repository.ts

```typescript
import { eq } from "drizzle-orm";
import { roleTable } from "../role/role.model";
import { userRoleTable } from "./user-role.model";
import { db } from "../../../common/config/database/database.config";

export const userRoleRepository = {
    getRoleListByUserUUIDRepository: async (userUuid: string) => {
        return await db
            .select({
                nama: roleTable.nama
            })
            .from(userRoleTable)
            .leftJoin(roleTable, eq(roleTable.uuid, userRoleTable.roleUuid))
            .where(eq(userRoleTable.userUuid, userUuid))
    }
}
```


#### 📁 File: /src/apps/auth/user/user.repository.ts

```typescript
import { eq, InferInsertModel } from "drizzle-orm";
import { db } from "../../../common/config/database/database.config";
import { userTable } from "./user.model";

export const userRepository = {
    getUserLoginDataByUsernameRepository: async (username: string) => {
        const [user] = await db
            .select({
                uuid: userTable.uuid,
                password: userTable.password
            })
            .from(userTable)
            .where(eq(userTable.username, username))

        return user
    },
    registerUserRepository: async (data: InferInsertModel<typeof userTable>) => {
        return await db
            .insert(userTable)
            .values(data)
    },
    getUserInfoRepository: async (userUuid: string) => {
        const [user] = await db
            .select({
                nama: userTable.nama,
                username: userTable.username
            })
            .from(userTable)
            .where(eq(userTable.uuid, userUuid))

        return user
    }
}
```

#### 📁 File: /src/apps/auth/user/user.service.ts

```typescript
import { BadRequestError, UnauthorizedError } from "../../../common/errors/app.error"
import { tokenRepository } from "../token/token.repository"
import { userRoleRepository } from "../user-role/user-role.repository"
import { userRepository } from "./user.repository"

export const userService = {
    loginService: async (data: any, accessTokenConfig: any, refreshTokenConfig: any, meta: any) => {
        meta.log.info(data, "SERVICE: userService.loginService called")

        const user = await userRepository.getUserLoginDataByUsernameRepository(data.username)

        if (!user) throw new UnauthorizedError("Invalid username or password")

        const isMatch = await Bun.password.verify(data.password, user.password, "bcrypt")

        if (!isMatch) throw new UnauthorizedError("Invalid username or password")

        const roles = await userRoleRepository.getRoleListByUserUUIDRepository(user.uuid)

        const accessTokenPayload = {
            sub: user.uuid,
            roles: roles.map(x => x.nama)
        }

        const refreshTokenPayload = {
            sub: user.uuid
        }

        const accessToken = await accessTokenConfig.sign(accessTokenPayload)
        const refreshToken = await refreshTokenConfig.sign(refreshTokenPayload)

        const expiresAt = new Date()
        expiresAt.setDate(expiresAt.getDate() + 7)

        await tokenRepository.createUserTokenRepository({
            userUuid: user.uuid,
            expiresAt,
            refreshToken,
        })

        return {
            accessToken,
            refreshToken
        }
    },
    refreshUserService: async (refreshToken: string, accessTokenConfig: any, refreshTokenConfig: any, meta: any) => {
        meta.log.info("SERVICE: userService.refreshUserService called")
        if (!refreshToken) throw new BadRequestError

        const refreshTokenVerify = await refreshTokenConfig.verify(refreshToken)

        if (!refreshTokenVerify) throw new UnauthorizedError("Invalid refresh token")

        const tokenOnDB = await tokenRepository.getUserTokenByRefreshTokenRepository(refreshToken)

        if (!tokenOnDB) throw new UnauthorizedError

        if (new Date() > tokenOnDB.expiresAt) {
            await tokenRepository.deleteUserTokenByUserUuidRepository(refreshTokenVerify.sub)
            throw new UnauthorizedError("Refresh token expired")
        }

        const roles = await userRoleRepository.getRoleListByUserUUIDRepository(tokenOnDB.userUuid)

        const accessTokenPayload = {
            sub: tokenOnDB.userUuid,
            roles: roles.map(x => x.nama)
        }

        const accessToken = await accessTokenConfig.sign(accessTokenPayload)

        return {
            accessToken
        }
    },
    registerService: async (data: any, meta: any) => {
        meta.log.info(data, "SERVICE: userService.registerService called")

        const passwordHash = await Bun.password.hash(data.password, {
            algorithm: "bcrypt"
        })

        await userRepository.registerUserRepository({
            nama: data.nama,
            password: passwordHash,
            username: data.username,
            uuid: crypto.randomUUID()
        })
    },
    getUserInfoService: async (meta: any) => {
        meta.log.info("SERVICE: userService.getUserInfoService called")

        const data = await userRepository.getUserInfoRepository(meta.userUuid)

        if (!data) throw new BadRequestError

        return data
    },
    logoutService: async (meta: any) => {
        meta.log.info("SERVICE: userService.logoutService called")
        await tokenRepository.deleteUserTokenByUserUuidRepository(meta.userUuid)
    }
}
```

#### 📁 File: /src/apps/auth/user/user.handler.ts

```typescript
import { AppUtil } from "../../../common/utils/app.util"
import { ApiResponseUtil } from "../../../common/utils/response.util"
import { userService } from "./user.service"

export const userHandler = {
    loginHandler: async ({ body, accessTokenConfig, refreshTokenConfig, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.loginHandler hit")

        const token = await userService.loginService(body, accessTokenConfig, refreshTokenConfig, meta)

        set.cookie = {
            refreshToken: {
                value: token.refreshToken,
                httpOnly: true,
                path: '/',
                secure: AppUtil.checkProductionType(),
                sameSite: 'lax',
            }
        }

        return ApiResponseUtil.success({
            data: token,
            message: "Login success"
        })
    },
    refreshUserHandler: async ({ cookie: { refreshToken }, accessTokenConfig, refreshTokenConfig, meta }: any) => {
        meta.log.info("HANDLER: userHandler.refreshUserHandler hit")

        const refreshTokenGet = refreshToken.value

        const token = await userService.refreshUserService(refreshTokenGet, accessTokenConfig, refreshTokenConfig, meta)

        return ApiResponseUtil.success({
            data: token
        })
    },
    registerHandler: async ({ body, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.registerHandler hit")

        await userService.registerService(body, meta)

        set.status = 201
        return ApiResponseUtil.success({
            message: "Registered"
        })
    },
    getUserInfoHandler: async ({ meta }: any) => {
        meta.log.info("HANDLER: userHandler.getUserInfoHandler hit")

        const data = await userService.getUserInfoService(meta)

        return ApiResponseUtil.success({
            data
        })
    },
    logoutHandler: async ({ cookie: { refreshToken }, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.logoutHandler hit")
        await userService.logoutService(meta)

        await refreshToken.remove()

        set.status = 204
    }
}
```

#### 📁 File: /src/apps/auth/user/user.schema.ts

```typescript
import { t } from "elysia";

export const UserLoginBodySchema = t.Object({
    username: t.String({
        maxLength: 50,
        minLength: 1,
        examples: ["username"]
    }),
    password: t.String({
        maxLength: 50,
        minLength: 1,
        examples: ["password"]
    })
})

export const UserRegisterBodySchema = t.Object({
    nama: t.String({
        maxLength: 50,
        minLength: 1,
        examples: ["nama"]
    }),
    username: t.String({
        maxLength: 50,
        minLength: 1,
        examples: ["username"]
    }),
    password: t.String({
        maxLength: 50,
        minLength: 1,
        examples: ["password"]
    })
})

export const UserLoginResponseSchema = t.Object({
    accessToken: t.String()
})

export const UserInfoResponseSchema = t.Object({
    nama: t.String(),
    username: t.String()
})
```

#### 📁 File: /src/apps/auth/user/user.route.ts

```typescript
import Elysia, { t } from "elysia";
import { BaseResponseSchema } from "../../../common/schemas/response.schema";
import { UserInfoResponseSchema, UserLoginBodySchema, UserLoginResponseSchema, UserRegisterBodySchema } from "./user.schema";
import { jwtMiddleware } from "../../../common/middlewares/jwt.middleware";
import { userHandler } from "./user.handler";

export const userRoute = (app: Elysia) => {
    return app
        .group("/user", group =>
            group
                .group("", noAuthGroup =>
                    noAuthGroup
                        .post("/login", userHandler.loginHandler, {
                            body: UserLoginBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Login"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                        .get("/refresh", userHandler.refreshUserHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Refresh"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                )
                .group("", group => 
                    group
                        .use(jwtMiddleware)
                        .post("/register", userHandler.registerHandler, {
                            body: UserRegisterBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Register"
                            },
                            response: {
                                201: BaseResponseSchema(t.Any())
                            }
                        })
                        .get("/user_info", userHandler.getUserInfoHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Information"
                            },
                            response: {
                                200: BaseResponseSchema(UserInfoResponseSchema)
                            }
                        })
                        .delete("/logout", userHandler.logoutHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Logout"
                            }
                        })
                )
        )
}
```

#### 📁 File: /src/apps/barang/barang.route.ts

Disini kita akan perbaharui untuk semua route barang hanya boleh dilakukan dengan akun yang sudah terauthetikasi

```typescript
import { BaseResponseSchema } from "../../common/schemas/response.schema";
import Elysia, { t } from "elysia";
import { barangHandler } from "./barang.handler";
import { jwtMiddleware } from "../../common/middlewares/jwt.middleware";
import { BarangBodySchema, BarangResponseSchema } from "./barang.schema";

export const barangRoute = (app: Elysia) => {
    return app
        .group("/barang", (group) =>
            group
                .use(jwtMiddleware)
                .get("/", barangHandler.getAllBarangHandler, {
                    detail: {
                        tags: ["Barang"],
                        summary: "Get All Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(t.Array(BarangResponseSchema))
                    }
                })
                .get("/:uuid", barangHandler.getBarangByUuidHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Get Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .post("/", barangHandler.createBarangHandler, {
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Create Data Barang"
                    },
                    response: {
                        201: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .put("/:uuid", barangHandler.updateBarangHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Update Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .delete("/:uuid", barangHandler.deleteBarangHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Delete Data Barang"
                    }
                })
        );
};
```

#### 📁 File: /src/routes/index.ts

```typescript
import Elysia from "elysia";
import { barangRoute } from "../apps/barang/barang.route";
import { userRoute } from "../apps/auth/user/user.route";

export const apiRoutes = (app: Elysia) =>
    app.group("/api", (group) =>
        group
            .use(userRoute)
            .use(barangRoute)
    );
```

#### 📁 File: /src/index.ts (Main file)

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";
import { appLogger } from "./common/config/logging/logging.config";
import { logMiddleware } from "./common/middlewares/logging.middleware";
import { jwtPlugin } from "./common/config/auth/jwt.config";

const app = new Elysia()
    .use(swagger({
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            },
            components: {
                securitySchemes: {
                    BearerAuth: {
                        type: 'http',
                        scheme: 'bearer',
                        bearerFormat: 'JWT'
                    }
                }
            }
        },
    }))
    .use(jwtPlugin)
    .use(logMiddleware)
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    appLogger.info(`APPLICATION: Graceful shutdown START`)

    await app.stop()
    appLogger.info(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    appLogger.info(`DATABASE: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            appLogger.info(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

lalu jalankan perintah ini untuk membuat migrasi database

```bash
bun db:generate
bun db:migrate
```

#### 📁 File: /src/common/config/database/seed.ts

Buatkan seed database untuk inject data user ke database

```typescript
import { db } from "./database.config";
import { appLogger } from "../logging/logging.config";
import { userRoleTable } from "../../../apps/auth/user-role/user-role.model";
import { userTable } from "../../../apps/auth/user/user.model";
import { roleTable } from "../../../apps/auth/role/role.model";

const seed = async () => {
    appLogger.info("Seeding database...");

    try {
        await db.delete(userRoleTable);
        await db.delete(userTable);
        await db.delete(roleTable);

        appLogger.info("Inserting roles...");
        await db.insert(roleTable).values([
            {
                uuid: 'c0f29810-dfe4-11f0-a259-145afc5d4423',
                nama: 'super_admin'
            },
            {
                uuid: 'e6df4ca8-dff1-11f0-a259-145afc5d4423',
                nama: 'accounting'
            }
        ]);

        appLogger.info("Inserting admin user...");

        const hashedPassword = await Bun.password.hash("admin", {
            algorithm: "bcrypt",
        });

        await db.insert(userTable).values({
            uuid: '5f522ed1-8a70-4c10-8ce4-b89c47b0a240',
            nama: 'ADMINISTRATOR',
            username: 'admin',
            password: hashedPassword
        });

        appLogger.info("Assigning roles to admin...");
        await db.insert(userRoleTable).values([
            {
                uuid: crypto.randomUUID(),
                userUuid: '5f522ed1-8a70-4c10-8ce4-b89c47b0a240',
                roleUuid: 'c0f29810-dfe4-11f0-a259-145afc5d4423'
            }
        ]);

        appLogger.info("Seeding completed successfully!");
        process.exit(0);
    } catch (error) {
        appLogger.error(error, "Seeding failed:");
        process.exit(1);
    }
};
seed();
```

#### 📁 File: `package.json`

Tambahkan perintah seed pada package.json

```json
"scripts": {
  "dev": "bun run --watch src/index.ts",
  "db:generate": "drizzle-kit generate",
  "db:migrate": "drizzle-kit migrate",
  "db:seed": "bun /src/common/config/database/seed.ts",
  "db:studio": "drizzle-kit studio"
}
```

Jalankan perintah berikut untuk menginisialisasi akun administrator kita

```bash
bun db:seed
```

10\. Menambahkan Redis untuk Blacklist Token
---------------------------------------

```plaintext
src/
├── apps/
│   |── auth/
│   |   |── role/
│   |   |   └── role.model.ts
│   |   |── token/
│   |   |   |── token.model.ts
│   |   |   └── token.repository.ts
│   |   |── user/
│   |   |   |── user.handler.ts
│   |   |   |── user.model.ts
│   |   |   |── user.repository.ts
│   |   |   |── user.route.ts
│   |   |   |── user.schema.ts
│   |   |   └── user.service.ts
│   |   └── user-role/
│   |       |── user-role.model.ts
│   |       └── user-role.repository.ts
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/
│   |   |   └── jwt.config.ts
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts
│   |   |── logging/
│   |   |   └── logging.config.ts
│   |   └── storage/ (+)
│   |       └── redis.config.ts (+)
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts
│   |   |── error.middleware.ts
│   |   └── logging.middleware.ts
│   |── schemas/
│   |   └── response.schema.ts
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

JWT bersifat stateless, artinya server tidak menyimpan data sesi. 

Masalahnya: jika user logout, token mereka tetap bisa digunakan hingga masa berlakunya (exp) habis. 

Dengan Redis, kita menyimpan "sidik jari" token yang sudah logout sebagai daftar hitam *(Blacklist)* di memori yang sangat cepat.

#### 📁 File: /src/common/storage/redis.config.ts

Kita menggunakan driver bawaan Bun (Bun.Redis) yang sangat cepat dan efisien.

```typescript
import { RedisClient } from "bun";
import Elysia from "elysia";
import { appLogger } from "../logging/logging.config";

export const cache = new RedisClient(Bun.env.REDIS_URL || "redis://localhost:6379");

export const checkRedisConnection = async () => {
    try {
        appLogger.info("REDIS: Checking connection...");
        const pong = await cache.ping(); 
        
        if (pong === "PONG") {
            appLogger.info("REDIS: Connected successfully!");
        }
    } catch (error) {
        appLogger.error("REDIS: Connection failed:");
        appLogger.error(error);
        process.exit(1); 
    }
};

export const redisPlugin = (app: Elysia) => app.decorate("cache", cache);
```
#### 📁 File: /src/apps/auth/user/user.handler.ts

Saat user logout, kita ambil *Access Token* client dan simpan ke Redis dengan prefix bl:. 

Kita beri waktu kedaluwarsa (TTL) selama 15 menit (sesuai umur Access Token) agar Redis tidak penuh dengan sampah.

```typescript
import { cache } from "../../../common/config/storage/redis.config"
import { AppUtil } from "../../../common/utils/app.util"
import { ApiResponseUtil } from "../../../common/utils/response.util"
import { userService } from "./user.service"

export const userHandler = {
    loginHandler: async ({ body, accessTokenConfig, refreshTokenConfig, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.loginHandler hit")

        const token = await userService.loginService(body, accessTokenConfig, refreshTokenConfig, meta)

        set.cookie = {
            refreshToken: {
                value: token.refreshToken,
                httpOnly: true,
                path: '/',
                secure: AppUtil.checkProductionType(),
                sameSite: 'lax',
            }
        }

        return ApiResponseUtil.success({
            data: token,
            message: "Login success"
        })
    },
    refreshUserHandler: async ({ cookie: { refreshToken }, accessTokenConfig, refreshTokenConfig, meta }: any) => {
        meta.log.info("HANDLER: userHandler.refreshUserHandler hit")

        const refreshTokenGet = refreshToken.value

        const token = await userService.refreshUserService(refreshTokenGet, accessTokenConfig, refreshTokenConfig, meta)

        return ApiResponseUtil.success({
            data: token
        })
    },
    registerHandler: async ({ body, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.registerHandler hit")

        await userService.registerService(body, meta)

        set.status = 201
        return ApiResponseUtil.success({
            message: "Registered"
        })
    },
    getUserInfoHandler: async ({ meta }: any) => {
        meta.log.info("HANDLER: userHandler.getUserInfoHandler hit")

        const data = await userService.getUserInfoService(meta)

        return ApiResponseUtil.success({
            data
        })
    },
    logoutHandler: async ({ cookie: { refreshToken }, request: { headers }, set, meta }: any) => {
        meta.log.info("HANDLER: userHandler.logoutHandler hit")
        await userService.logoutService(meta)

        await refreshToken.remove()

        const token = headers.get("authorization").slice(7)

        await cache.set(`bl:${token}`, 'true', 'EX', 900)

        set.status = 204
    }
}
```

#### 📁 File: /src/common/middlewares/jwt.middleware.ts

Sekarang, "Satpam" kita (Middleware) akan bertanya dulu ke Redis sebelum mengizinkan user masuk.

```typescript
import Elysia from "elysia";
import { UnauthorizedError } from "../errors/app.error";
import { cache } from "../config/storage/redis.config";

export const jwtMiddleware = (app: Elysia) =>
    app
        .derive(async ({ accessTokenConfig, request, meta }: any) => {
            const auth = request.headers.get("authorization")

            if (!auth?.startsWith("Bearer ")) throw new UnauthorizedError

            const token = auth.slice(7)

            const isBlacklisted = await cache.exists(`bl:${token}`)
            if (isBlacklisted) throw new UnauthorizedError

            const payload = await accessTokenConfig.verify(token)

            if (!payload) throw new UnauthorizedError

            meta.userUuid = payload.sub
            meta.log = meta.log.child({ user: payload.sub })

            return {
                meta
            }
        })
```

### index.ts (Main file)

Disini kita daftarkan redis ke index.ts (Main file)

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";
import { appLogger } from "./common/config/logging/logging.config";
import { logMiddleware } from "./common/middlewares/logging.middleware";
import { jwtPlugin } from "./common/config/auth/jwt.config";
import { cache, checkRedisConnection } from "./common/config/storage/redis.config";

const app = new Elysia()
    .use(swagger({
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            },
            components: {
                securitySchemes: {
                    BearerAuth: {
                        type: 'http',
                        scheme: 'bearer',
                        bearerFormat: 'JWT'
                    }
                }
            }
        },
    }))
    .use(jwtPlugin)
    .use(logMiddleware)
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    appLogger.info(`APPLICATION: Graceful shutdown START`)

    await app.stop()
    appLogger.info(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    appLogger.info(`DATABASE: End connection`)

    cache.close();
    appLogger.info(`REDIS: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    await checkRedisConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            appLogger.info(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```


11\. CRUD dengan fitur SOFT DELETE
---------------------------------------

Dalam sistem profesional, kita jarang menggunakan perintah DELETE permanen. Sebagai gantinya, kita menggunakan kolom enabled. Keuntungannya: data masih bisa dipulihkan, dan kita bisa melakukan audit jika ada penghapusan yang tidak sah.

#### 📁 File: `/src/common/interfaces/context.interface.ts`

Kita perlu memastikan userUuid dari JWT tersedia di seluruh lapisan aplikasi agar kita tahu siapa yang sedang melakukan aksi.

```typescript
export interface RequestMeta {
    log: any;
    userAgent: string;
    userUuid: string;
    ipAddress: string;
    requestId: string;
    logPath: string;
    logMethod: string;
    startTime: number;
}
```
#### 📁 File: /src/apps/barang/barang.model.ts

Disini kita akan membuat fitur CRUD kita mengimplementasikan beberapa attribut kontrol yaitu (created_at, updated_at, created_by, updated_by, enabled)

```typescript
import { sql } from "drizzle-orm";
import { mysqlTable, varchar, decimal, text, int, timestamp, boolean } from "drizzle-orm/mysql-core";

export const barangTable = mysqlTable("barang_tab", {
    id: int("id").autoincrement().primaryKey(),
    uuid: varchar("uuid", { length: 36 }).$default(() => crypto.randomUUID()),
    nama: varchar("nama", { length: 255 }).notNull(),
    harga: decimal("harga", { precision: 12, scale: 2 }).notNull(),
    detail: text("detail"),

    createdAt: timestamp("created_at").notNull().default(sql`CURRENT_TIMESTAMP`),
    updatedAt: timestamp("updated_at")
        .notNull()
        .default(sql`CURRENT_TIMESTAMP`)
        .onUpdateNow(),
    createdBy: varchar("created_by", { length: 36 }).notNull(),
    updatedBy: varchar("updated_by", { length: 36 }).default("Empty"),
    enabled: boolean("enabled").default(true)
});
```

#### 📁 File: /src/apps/barang/barang.repository.ts

Di level repository, setiap query SELECT sekarang harus menyertakan kondisi enabled = true, dan DELETE diubah menjadi UPDATE.

```typescript
import { barangTable } from "./barang.model";
import { db } from "../../common/config/database/database.config";
import { and, eq, InferInsertModel } from "drizzle-orm";
import { RequestMeta } from "../../common/interfaces/context.interface";

export const barangRepository = {
    getAllBarangRepository: async () => {
        return await db
            .select()
            .from(barangTable)
            .where(
                eq(barangTable.enabled, true)
            )
    },
    getBarangByUuidRepository: async (uuid: string) => {
        const [data] = await db
            .select()
            .from(barangTable)
            .where(
                and(
                    eq(barangTable.uuid, uuid),
                    eq(barangTable.enabled, true)
                )
            ).limit(1)
        return data
    },
    createBarangRepository: async (data: InferInsertModel<typeof barangTable>, meta: RequestMeta) => {
        const created = await db
            .insert(barangTable)
            .values({
                ...data,
                createdBy: meta.userUuid
            })
        return created
    },
    updateBarangRepository: async (uuid: string, data: InferInsertModel<typeof barangTable>, meta: RequestMeta) => {
        const updated = await db
            .update(barangTable)
            .set({
                ...data,
                updatedBy: meta.userUuid
            })
            .where(
                and(
                    eq(barangTable.uuid, uuid),
                    eq(barangTable.enabled, true)
                )
            )
        return updated
    },
    deleteBarangRepository: async (uuid: string, meta: RequestMeta) => {
        const deleted = await db
            .update(barangTable)
            .set({
                enabled: false,
                updatedBy: meta.userUuid
            })
            .where(
                and(
                    eq(barangTable.uuid, uuid),
                    eq(barangTable.enabled, true)
                )
            )
        return deleted
    },
}
```

#### 📁 File: /src/apps/barang/barang.service.ts

Kita akan mengirimkan informasi meta ke repository

```typescript
import { BadRequestError, NotFoundError } from "../../common/errors/app.error";
import { RequestMeta } from "../../common/interfaces/context.interface";
import { barangRepository } from "./barang.repository";

export const barangService = {
    getAllBarangService: async (meta: RequestMeta) => {
        meta.log.info("SERVICE: barangService.getAllBarangService called")
        const data = await barangRepository.getAllBarangRepository()
        return data
    },
    getBarangByUuidService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info({ uuid }, "SERVICE: barangService.getBarangByUuidService called")
        const data = await barangRepository.getBarangByUuidRepository(uuid)

        if (!data) {
            throw new NotFoundError
        }

        return data
    },
    createBarangService: async (data: any, meta: RequestMeta) => {
        meta.log.info(data, "SERVICE: barangService.createBarangService called")
        const uuid = crypto.randomUUID()
        data.uuid = uuid

        const created = await barangRepository.createBarangRepository(data, meta)

        if (!created || created[0].affectedRows == 0) {
            throw new BadRequestError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    updateBarangService: async (uuid: string, data: any, meta: RequestMeta) => {
        meta.log.info({ uuid, data }, "SERVICE: barangService.updateBarangService called")
        const updated = await barangRepository.updateBarangRepository(uuid, data, meta)

        if (!updated || updated[0].affectedRows == 0) {
            throw new NotFoundError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    deleteBarangService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info({ uuid }, "SERVICE: barangService.deleteBarangService called")
        const deleted = await barangRepository.deleteBarangRepository(uuid, meta)

        if (!deleted || deleted[0].affectedRows == 0) {
            throw new NotFoundError
        }
    }
}
```

Jalankan perintah berikut untuk update table barang_tab

```bash
bun db:generate
bun db:migrate
```

12\. Menambahkan Audit Log
---------------------------------------

```plaintext
src/
├── apps/
│   |── audit/ (+)
│   |   └── audit.model.ts (+)
│   |── auth/
│   |   |── role/
│   |   |   └── role.model.ts
│   |   |── token/
│   |   |   |── token.model.ts
│   |   |   └── token.repository.ts
│   |   |── user/
│   |   |   |── user.handler.ts
│   |   |   |── user.model.ts
│   |   |   |── user.repository.ts
│   |   |   |── user.route.ts
│   |   |   |── user.schema.ts
│   |   |   └── user.service.ts
│   |   └── user-role/
│   |       |── user-role.model.ts
│   |       └── user-role.repository.ts
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/
│   |   |   └── jwt.config.ts
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts
│   |   |── logging/
│   |   |   └── logging.config.ts
│   |   └── storage/
│   |       └── redis.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts
│   |   |── error.middleware.ts
│   |   └── logging.middleware.ts
│   |── schemas/
│   |   └── response.schema.ts
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

Audit Log bukan sekadar catatan, melainkan bukti otentik perubahan data. Kita menggunakan Database Transactions (db.transaction) untuk memastikan bahwa data utama dan catatan log-nya disimpan secara "All or Nothing"—jika gagal mencatat log, maka perubahan data utama juga akan dibatalkan (rollback).

Mengapa Menggunakan Transaction?
1. **Atomicity (A dari ACID)**: Tanpa transaksi, jika server mati tepat setelah data barang di-update tapi sebelum audit log tercatat, kita akan kehilangan riwayat perubahan tersebut selamanya. Transaksi menjamin kedua operasi tersebut berhasil secara utuh.

2. **Snapshot Consistency**: Saat melakukan UPDATE, kita mengambil oldData di dalam blok transaksi yang sama. Ini memastikan bahwa data yang kita catat sebagai "Data Lama" benar-benar data sesaat sebelum perubahan dilakukan, menghindari race condition jika ada user lain yang juga mengubah data tersebut.

3. **Traceability**: Dengan kolom ipAddress dan userAgent, kita bisa melacak jika ada aksi mencurigakan (misal: perubahan harga barang dari IP yang tidak dikenal).

#### 📁 File: /src/apps/audit/audit.model.ts

Tabel ini dirancang fleksibel menggunakan tipe data JSON untuk menyimpan oldData dan newData, sehingga bisa digunakan oleh entitas apa pun (Barang, User, dll).

```typescript
import { sql } from "drizzle-orm";
import { int, json, mysqlTable, timestamp, varchar } from "drizzle-orm/mysql-core";

export const auditLogTable = mysqlTable("audit_log_tab", {
    id: int("id").autoincrement().primaryKey(),
    uuid: varchar("uuid", { length: 36 }).$default(() => crypto.randomUUID()),
    userUuid: varchar("user_uuid", { length: 36 }),
    action: varchar("action", { length: 50 }).notNull(),
    entity: varchar("entity", { length: 50 }).notNull(),
    entityUuid: varchar("entity_uuid", { length: 36 }),
    oldData: json("old_data"),
    newData: json("new_data"),
    requestId: varchar("request_id", { length: 45 }),
    ipAddress: varchar("ip_address", { length: 45 }),
    userAgent: varchar("user_agent", { length: 512 }),
    createdAt: timestamp("created_at").default(sql`CURRENT_TIMESTAMP`)
});
```

#### 📁 File: /src/apps/barang/barang.repository.ts

Kita membungkus operasi database ke dalam sebuah transaksi. Hal ini krusial untuk menjaga Integritas Data.

```typescript
import { barangTable } from "./barang.model";
import { db } from "../../common/config/database/database.config";
import { and, eq, InferInsertModel } from "drizzle-orm";
import { RequestMeta } from "../../common/interfaces/context.interface";
import { auditLogTable } from "../audit/audit.model";

export const barangRepository = {
    getAllBarangRepository: async () => {
        return await db
            .select()
            .from(barangTable)
            .where(
                eq(barangTable.enabled, true)
            )
    },
    getBarangByUuidRepository: async (uuid: string) => {
        const [data] = await db
            .select()
            .from(barangTable)
            .where(
                and(
                    eq(barangTable.uuid, uuid),
                    eq(barangTable.enabled, true)
                )
            ).limit(1)
        return data
    },
    createBarangRepository: async (data: InferInsertModel<typeof barangTable>, meta: RequestMeta) => {
        const createdResult = await db.transaction(async (tx) => {
            const created = await tx
                .insert(barangTable)
                .values({
                    ...data,
                    createdBy: meta.userUuid
                })

            await tx
                .insert(auditLogTable)
                .values({
                    action: "CREATE",
                    entity: "barang",
                    entityUuid: data.uuid,
                    ipAddress: meta.ipAddress,
                    requestId: meta.requestId,
                    newData: data,
                    userAgent: meta.userAgent,
                    userUuid: meta.userUuid
                })

            return created
        })

        return createdResult
    },
    updateBarangRepository: async (uuid: string, data: InferInsertModel<typeof barangTable>, meta: RequestMeta) => {
        const updatedResult = await db.transaction(async (tx) => {

            const [oldData] = await tx
                .select()
                .from(barangTable)
                .where(
                    and(
                        eq(barangTable.uuid, uuid),
                        eq(barangTable.enabled, true)
                    )
                ).limit(1)

            const updated = await tx
                .update(barangTable)
                .set({
                    ...data,
                    updatedBy: meta.userUuid
                })
                .where(
                    and(
                        eq(barangTable.uuid, uuid),
                        eq(barangTable.enabled, true)
                    )
                )

            await tx
                .insert(auditLogTable)
                .values({
                    action: "UPDATE",
                    entity: "barang",
                    entityUuid: uuid,
                    ipAddress: meta.ipAddress,
                    newData: data,
                    oldData: oldData,
                    requestId: meta.requestId,
                    userAgent: meta.userAgent,
                    userUuid: meta.userUuid
                })

            return updated
        })

        return updatedResult
    },
    deleteBarangRepository: async (uuid: string, meta: RequestMeta) => {

        const deletedResult = await db.transaction(async (tx) => {

            const [oldData] = await tx
                .select()
                .from(barangTable)
                .where(
                    and(
                        eq(barangTable.uuid, uuid),
                        eq(barangTable.enabled, true)
                    )
                ).limit(1)

            const deleted = await tx
                .update(barangTable)
                .set({
                    enabled: false,
                    updatedBy: meta.userUuid
                })
                .where(
                    and(
                        eq(barangTable.uuid, uuid),
                        eq(barangTable.enabled, true)
                    )
                )

            await tx
                .insert(auditLogTable)
                .values({
                    action: "DELETE",
                    entity: "barang",
                    entityUuid: uuid,
                    ipAddress: meta.ipAddress,
                    newData: {
                        uuid,
                        enabled: false
                    },
                    requestId: meta.requestId,
                    oldData: oldData,
                    userAgent: meta.userAgent,
                    userUuid: meta.userUuid
                })

            return deleted
        })

        return deletedResult
    },
}
```

Jalankan perintah berikut untuk membuat table audit_log_tab

```bash
bun db:generate
bun db:migrate
```

13\. Menambahkan Akses Berbasis Role (RBAC)
---------------------------------------

Setelah kita memiliki identitas user (Authentication), sekarang kita menentukan apa yang boleh mereka lakukan (Authorization). Kita akan membedakan antara user biasa (hanya bisa melihat data) dan super_admin (bisa memodifikasi data).

#### 📁 File: `/src/common/interfaces/context.interface.ts`

Kita perlu memastikan userRoles dari JWT tersedia di seluruh lapisan aplikasi agar kita tahu siapa dan roles yang sedang melakukan aksi.

```typescript
export interface RequestMeta {
    log: any;
    userAgent: string;
    userUuid: string;
    userRoles: string[];
    ipAddress: string;
    requestId: string;
    logPath: string;
    logMethod: string;
    startTime: number;
}
```

#### 📁 File: /src/common/errors/app.error.ts

Kita menambahkan ForbiddenError. Perbedaannya dengan Unauthorized:

1. **Unauthorized (401)**: Kami tidak tahu siapa kita (belum login).

2. **Forbidden (403)**: Kami tahu siapa kita, tapi kita tidak punya izin untuk melakukan ini.

```typescript
export class AppError extends Error {
    constructor(
        public statusCode: number,
        public message: string,
        public code: string
    ) {
        super(message);
        this.name = 'AppError';
    }
}

export class NotFoundError extends AppError {
    constructor(message = "Not found") {
        super(404, message, "NOT_FOUND");
    }
}

export class BadRequestError extends AppError {
    constructor(message = "Invalid request data") {
        super(400, message, "BAD_REQUEST");
    }
}

export class UnauthorizedError extends AppError {
    constructor(message = "Unauthorized") {
        super(401, message, "UNAUTHORIZED");
    }
}

export class ForbiddenError extends AppError {
    constructor(message = "Forbidden: Access Denied") {
        super(403, message, "FORBIDDEN");
    }
}
```

#### 📁 File: /src/common/middlewares/jwt.middleware.ts

Elysia memiliki fitur unik bernama Macro. Ini memungkinkan kita membuat "properti kustom" pada rute kita. Di sini, kita membuat properti roles.

Mengapa Macro Lebih Baik?

1. **Readability**: Anda bisa melihat hak akses sebuah rute langsung pada konfigurasinya, tanpa harus masuk ke dalam fungsi handler.

2. **Centralized Logic**: Logika pengecekan role hanya ditulis satu kali di middleware. Jika suatu saat Anda ingin mengubah cara pengecekan (misalnya: menambahkan fitur "Super User" yang bisa akses segalanya), Anda cukup mengubah satu tempat saja.

3. **Fail-Fast**: Dengan menggunakan beforeHandle di dalam macro, Elysia akan menghentikan request sebelum logika bisnis di Service atau query ke Database dijalankan. Ini menghemat resource server.

```typescript
import Elysia from "elysia";
import { ForbiddenError, UnauthorizedError } from "../errors/app.error";
import { cache } from "../config/storage/redis.config";

export const jwtMiddleware = (app: Elysia) =>
    app
        .macro("roles", (authorizedRoles: string[]) => {
            return {
                beforeHandle: ({ meta }: any) => {
                    const hasAccess = meta.userRoles.some((role: string) =>
                        authorizedRoles.includes(role)
                    )
                    if (!hasAccess) {
                        throw new ForbiddenError
                    }
                }
            }
        })
        .derive(async ({ accessTokenConfig, request, meta }: any) => {
            const auth = request.headers.get("authorization")

            if (!auth?.startsWith("Bearer ")) throw new UnauthorizedError

            const token = auth.slice(7)

            const isBlacklisted = await cache.exists(`bl:${token}`)
            if (isBlacklisted) throw new UnauthorizedError

            const payload = await accessTokenConfig.verify(token)

            if (!payload) throw new UnauthorizedError

            meta.userUuid = payload.sub
            meta.userRoles = payload.roles
            meta.log = meta.log.child({ user: payload.sub })

            return {
                meta
            }
        })
```


#### 📁 File: /src/apps/barang/barang.route.ts

Sekarang, kita bisa mengamankan rute `(Declarative Access Control)` hanya dengan menambahkan satu baris kode roles: ["super_admin"].

User biasa tetap bisa memanggil GET, tapi akan ditolak saat mencoba POST, PUT, atau DELETE.

```typescript
import { BarangBodySchema, BarangResponseSchema } from "./barang.schema";
import { BaseResponseSchema } from "../../common/schemas/response.schema";
import Elysia, { t } from "elysia";
import { barangHandler } from "./barang.handler";
import { jwtMiddleware } from "../../common/middlewares/jwt.middleware";

export const barangRoute = (app: Elysia) => {
    return app
        .group("/barang", (group) =>
            group
                .use(jwtMiddleware)
                .get("/", barangHandler.getAllBarangHandler, {
                    detail: {
                        tags: ["Barang"],
                        summary: "Get All Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(t.Array(BarangResponseSchema))
                    }
                })
                .get("/:uuid", barangHandler.getBarangByUuidHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Get Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .post("/", barangHandler.createBarangHandler, {
                    roles: ["super_admin"],
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Create Data Barang"
                    },
                    response: {
                        201: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .put("/:uuid", barangHandler.updateBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Update Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .delete("/:uuid", barangHandler.deleteBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Delete Data Barang"
                    }
                })
        );
};
```


#### 📁 File: /src/apps/auth/user/user.route.ts

Fitur registrasi user baru sekarang diproteksi. Hanya *super_admin* yang bisa mendaftarkan user baru ke dalam sistem.

```typescript
import Elysia, { t } from "elysia";
import { BaseResponseSchema } from "../../../common/schemas/response.schema";
import { UserInfoResponseSchema, UserLoginBodySchema, UserLoginResponseSchema, UserRegisterBodySchema } from "./user.schema";
import { jwtMiddleware } from "../../../common/middlewares/jwt.middleware";
import { userHandler } from "./user.handler";

export const userRoute = (app: Elysia) => {
    return app
        .group("/user", group =>
            group
                .group("", noAuthGroup =>
                    noAuthGroup
                        .post("/login", userHandler.loginHandler, {
                            body: UserLoginBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Login"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                        .get("/refresh", userHandler.refreshUserHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Refresh"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                )
                .group("", group => 
                    group
                        .use(jwtMiddleware)
                        .post("/register", userHandler.registerHandler, {
                            roles: ["super_admin"],
                            body: UserRegisterBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Register"
                            },
                            response: {
                                201: BaseResponseSchema(t.Any())
                            }
                        })
                        .get("/user_info", userHandler.getUserInfoHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Information"
                            },
                            response: {
                                200: BaseResponseSchema(UserInfoResponseSchema)
                            }
                        })
                        .delete("/logout", userHandler.logoutHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Logout"
                            }
                        })
                )
        )
}
```


14\. Menambahkan Rate Limiter
---------------------------------------

```plaintext
src/
├── apps/
│   |── audit/
│   |   └── audit.model.ts
│   |── auth/
│   |   |── role/
│   |   |   └── role.model.ts
│   |   |── token/
│   |   |   |── token.model.ts
│   |   |   └── token.repository.ts
│   |   |── user/
│   |   |   |── user.handler.ts
│   |   |   |── user.model.ts
│   |   |   |── user.repository.ts
│   |   |   |── user.route.ts
│   |   |   |── user.schema.ts
│   |   |   └── user.service.ts
│   |   └── user-role/
│   |       |── user-role.model.ts
│   |       └── user-role.repository.ts
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/
│   |   |   └── jwt.config.ts
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts
│   |   |── logging/
│   |   |   └── logging.config.ts
│   |   └── storage/
│   |       └── redis.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts
│   |   |── error.middleware.ts
│   |   |── logging.middleware.ts
│   |   └── rate-limit.middleware.ts (+)
│   |── schemas/
│   |   └── response.schema.ts
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       └── response.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```


Rate Limiter bekerja dengan menghitung berapa kali sebuah identitas (User ID atau IP Address) memanggil API dalam jendela waktu tertentu. Kita kembali menggunakan Redis karena kecepatannya dalam melakukan operasi increment dan expiration.

#### 1. Multi-Layer Protection:

* **Global Limit**: (80 req/menit) Melindungi server secara keseluruhan dari trafik abnormal.
* **Feature Limit**: (60 req/menit) Melindungi database dari query berat pada modul Barang.
* **Security Limit**: (3 req/15 menit) Sangat Penting! Melindungi endpoint /login dari serangan Brute Force. Penyerang hanya punya 3 kesempatan sebelum dikunci selama 15 menit.

#### 2. Distributed State
Karena data disimpan di Redis, jika Anda menjalankan 5 instance API (Load Balancing), limit tetap akan terhitung secara akurat bagi user tersebut di semua instance.

#### 3. RFC Standard Headers
Penggunaan header seperti RateLimit-Limit dan Retry-After sangat membantu frontend untuk menampilkan pesan tunggu yang akurat kepada user.



#### 📁 File: /src/common/errors/app.error.ts

Kita menambahkan error khusus agar klien tahu bahwa mereka harus berhenti sejenak sebelum mencoba lagi.

```typescript
export class AppError extends Error {
    constructor(
        public statusCode: number,
        public message: string,
        public code: string
    ) {
        super(message);
        this.name = 'AppError';
    }
}

export class NotFoundError extends AppError {
    constructor(message = "Not found") {
        super(404, message, "NOT_FOUND");
    }
}

export class BadRequestError extends AppError {
    constructor(message = "Invalid request data") {
        super(400, message, "BAD_REQUEST");
    }
}

export class UnauthorizedError extends AppError {
    constructor(message = "Unauthorized") {
        super(401, message, "UNAUTHORIZED");
    }
}

export class ForbiddenError extends AppError {
    constructor(message = "Forbidden: Access Denied") {
        super(403, message, "FORBIDDEN");
    }
}

export class TooManyRequestError extends AppError {
    constructor(message = "Too Many Request") {
        super(429, message, "TOO_MANY_REQUEST");
    }
}
```

#### 📁 File: /src/common/middlewares/rate-limit.middleware.ts

Middleware ini bersifat dinamis. Anda bisa menentukan nama grup, jumlah limit, dan durasi waktu.

```typescript
import Elysia from "elysia";
import { TooManyRequestError } from "../errors/app.error";
import { cache } from "../config/storage/redis.config";

export const rateLimiter = (groupName: string, limit: number, duration: number) => (app: Elysia) =>
    app
        .onBeforeHandle(async ({ request, set, meta }: any) => {
            const id = meta.userUuid || request.headers.get('x-forwarded-for') || 'anonymous';

            const key = `rl:${groupName}:${id}`;

            const current = await cache.incr(key);

            if (current === 1) {
                await cache.expire(key, duration);
            }

            const ttl = await cache.ttl(key);

            const remaining = Math.max(0, limit - current);

            set.headers['RateLimit-Limit'] = limit.toString();
            set.headers['RateLimit-Remaining'] = remaining.toString();
            set.headers['RateLimit-Reset'] = ttl.toString();

            set.headers['X-RateLimit-Group'] = groupName;

            if (current > limit) {
                set.headers['Retry-After'] = ttl.toString();
                throw new TooManyRequestError
            }
        })
```


#### 📁 File: /src/apps/barang/barang.route.ts

Kita akan membuat rateLimiter khusus route barang hanya menerima request maximal 60 kali request dalam 60 detik (1 menit)

```typescript
import { BarangBodySchema, BarangResponseSchema } from "./barang.schema";
import { BaseResponseSchema } from "../../common/schemas/response.schema";
import Elysia, { t } from "elysia";
import { barangHandler } from "./barang.handler";
import { jwtMiddleware } from "../../common/middlewares/jwt.middleware";
import { rateLimiter } from "../../common/middlewares/rate-limit.middleware";

export const barangRoute = (app: Elysia) => {
    return app
        .group("/barang", (group) =>
            group
                .use(jwtMiddleware)
                .use(rateLimiter("barang", 60, 60))
                .get("/", barangHandler.getAllBarangHandler, {
                    detail: {
                        tags: ["Barang"],
                        summary: "Get All Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(t.Array(BarangResponseSchema))
                    }
                })
                .get("/:uuid", barangHandler.getBarangByUuidHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Get Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .post("/", barangHandler.createBarangHandler, {
                    roles: ["super_admin"],
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Create Data Barang"
                    },
                    response: {
                        201: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .put("/:uuid", barangHandler.updateBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Update Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .delete("/:uuid", barangHandler.deleteBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Delete Data Barang"
                    }
                })
        );
};
```

#### 📁 File: /src/apps/auth/user/user.route.ts

Kita akan membuat rateLimiter login dan refresh hanya menerima request maximal 3 kali request dalam 900 detik (15 menit)

```typescript
import Elysia, { t } from "elysia";
import { BaseResponseSchema } from "../../../common/schemas/response.schema";
import { UserInfoResponseSchema, UserLoginBodySchema, UserLoginResponseSchema, UserRegisterBodySchema } from "./user.schema";
import { jwtMiddleware } from "../../../common/middlewares/jwt.middleware";
import { userHandler } from "./user.handler";
import { rateLimiter } from "../../../common/middlewares/rate-limit.middleware";

export const userRoute = (app: Elysia) => {
    return app
        .group("/user", group =>
            group
                .group("", noAuthGroup =>
                    noAuthGroup
                        .use(rateLimiter("/auth", 3, 900))
                        .post("/login", userHandler.loginHandler, {
                            body: UserLoginBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Login"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                        .get("/refresh", userHandler.refreshUserHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Refresh"
                            },
                            response: {
                                200: BaseResponseSchema(UserLoginResponseSchema)
                            }
                        })
                )
                .group("", group => 
                    group
                        .use(jwtMiddleware)
                        .post("/register", userHandler.registerHandler, {
                            roles: ["super_admin"],
                            body: UserRegisterBodySchema,
                            detail: {
                                tags: ["User"],
                                summary: "User Register"
                            },
                            response: {
                                201: BaseResponseSchema(t.Any())
                            }
                        })
                        .get("/user_info", userHandler.getUserInfoHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Information"
                            },
                            response: {
                                200: BaseResponseSchema(UserInfoResponseSchema)
                            }
                        })
                        .delete("/logout", userHandler.logoutHandler, {
                            detail: {
                                tags: ["User"],
                                summary: "User Logout"
                            }
                        })
                )
        )
}
```


### index.ts (Main file)

Kita akan membuat rateLimiter global hanya menerima request maximal 80 kali request dalam 60 detik (1 menit)

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";
import { appLogger } from "./common/config/logging/logging.config";
import { logMiddleware } from "./common/middlewares/logging.middleware";
import { jwtPlugin } from "./common/config/auth/jwt.config";
import { cache, checkRedisConnection } from "./common/config/storage/redis.config";
import { rateLimiter } from "./common/middlewares/rate-limit.middleware";

const app = new Elysia()
    .use(swagger({
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            },
            components: {
                securitySchemes: {
                    BearerAuth: {
                        type: 'http',
                        scheme: 'bearer',
                        bearerFormat: 'JWT'
                    }
                }
            }
        },
    }))
    .use(rateLimiter("app", 80, 60))
    .use(jwtPlugin)
    .use(logMiddleware)
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    appLogger.info(`APPLICATION: Graceful shutdown START`)

    await app.stop()
    appLogger.info(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    appLogger.info(`DATABASE: End connection`)

    cache.close();
    appLogger.info(`REDIS: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    await checkRedisConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            appLogger.info(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```

15\. Mengimplementasi Idempotency Key
---------------------------------------
```plaintext
src/
├── apps/
│   |── audit/
│   |   └── audit.model.ts
│   |── auth/
│   |   |── role/
│   |   |   └── role.model.ts
│   |   |── token/
│   |   |   |── token.model.ts
│   |   |   └── token.repository.ts
│   |   |── user/
│   |   |   |── user.handler.ts
│   |   |   |── user.model.ts
│   |   |   |── user.repository.ts
│   |   |   |── user.route.ts
│   |   |   |── user.schema.ts
│   |   |   └── user.service.ts
│   |   └── user-role/
│   |       |── user-role.model.ts
│   |       └── user-role.repository.ts
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/
│   |   |   └── jwt.config.ts
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts
│   |   |── logging/
│   |   |   └── logging.config.ts
│   |   └── storage/
│   |       └── redis.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts
│   |   |── idempotency.middleware.ts (+)
│   |   |── error.middleware.ts
│   |   |── logging.middleware.ts
│   |   |── rate-limit.middleware.ts
│   |   └── sanitizer.middleware.ts
│   |── schemas/
│   |   |── idempotency.schema.ts (+)
│   |   └── response.schema.ts
│   |── security/
│   |   └── app.security.ts
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       |── response.util.ts
│       └── security.util.ts
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

**Idempotency Key** adalah sebuah unique identifier (biasanya berupa UUID) yang dikirim oleh klien ke server untuk memastikan bahwa sebuah operasi hanya diproses tepat satu kali, meskipun permintaan tersebut terkirim berulang kali (akibat gangguan jaringan atau retry otomatis).

Dalam konteks CRUD barang menggunakan **Drizzle ORM** yang Anda lampirkan, berikut adalah penjelasan mendalamnya:

**Kenapa Butuh di CRUD Barang?**

Bayangkan skenario berikut pada operasi Create (POST):

* User menekan tombol "Tambah Barang".

* Koneksi internet terputus tepat setelah data sampai di server, tapi sebelum server sempat mengirim respon "Sukses".

* Aplikasi (atau user) menekan tombol "Tambah" lagi karena merasa gagal.

* Tanpa idempotencyKey, server akan membuat dua barang yang sama di database.

Dengan `idempotencyKey`, server akan mengecek: "Apakah saya sudah pernah memproses request dengan key ini?". Jika sudah, server cukup mengembalikan respon yang disimpan sebelumnya tanpa menambah data baru.


#### 📁 File: /src/common/interfaces/context.inteface.ts

```javascript
export interface RequestMeta {
    log: any;
    userAgent: string;
    userUuid: string;
    userRoles: string[];
    idempotencyKey: string;
    ipAddress: string;
    requestId: string;
    logPath: string;
    logMethod: string;
    startTime: number;
}
```

#### 📁 File: /src/apps/barang/barang.model.ts

Dalam skema barangTable yang Anda buat, kolom idempotencyKey berfungsi sebagai "penjaga gerbang":

```javascript
import { sql } from "drizzle-orm";
import { mysqlTable, varchar, decimal, text, int, timestamp, boolean } from "drizzle-orm/mysql-core";

export const barangTable = mysqlTable("barang_tab", {
    id: int("id").autoincrement().primaryKey(),
    uuid: varchar("uuid", { length: 36 }).$default(() => crypto.randomUUID()),
    nama: varchar("nama", { length: 255 }).notNull(),
    harga: decimal("harga", { precision: 12, scale: 2 }).notNull(),
    detail: text("detail"),

    createdAt: timestamp("created_at").notNull().default(sql`CURRENT_TIMESTAMP`),
    updatedAt: timestamp("updated_at")
        .notNull()
        .default(sql`CURRENT_TIMESTAMP`)
        .onUpdateNow(),
    idempotencyKey: varchar("idempotency_key", { length: 36 }).notNull().unique("idempotency_key_idx"),
    createdBy: varchar("created_by", { length: 36 }).notNull(),
    updatedBy: varchar("updated_by", { length: 36 }).default("Empty"),
    enabled: boolean("enabled").default(true)
});
```

#### 📁 File: /src/common/schemas/idempotency.schema.ts

```javascript
import { t } from "elysia";

export const IdempotencyHeaderSchema = t.Object({
    "x-idempotency-key": t.String({
        description: "Unique UUID for idempotency. Prevents duplicate data on retry.",
        format: "uuid",
        error: "x-idempotency-key header is required for POST requests"
    })
})
```

#### 📁 File: /src/common/middlewares/idempotency.middleware.ts

```javascript
import Elysia from "elysia";
import { BadRequestError } from "../errors/app.error";
import { cache } from "../config/storage/redis.config";
import { RequestMeta } from "../interfaces/context.interface";

export const idempotencyMiddleware = (app: Elysia) =>
    app
        .derive(({ request, meta }: any) => {
            if (request.method === "POST") {
                const idempotencyKey = request.headers.get("x-idempotency-key");

                if (!idempotencyKey) {
                    throw new BadRequestError("x-idempotency-key header is required for POST requests")
                }

                meta.log = meta.log.child({ idempotencyKey })

                const idempotencyMeta = {
                    ...meta,
                    idempotencyKey
                } as RequestMeta

                return {
                    meta: idempotencyMeta
                }
            }
        })
        .onBeforeHandle(async ({ request, set, meta }: any) => {
            if (request.method === "POST") {
                const cachedResponse = await cache.get(`idmp:${meta.idempotencyKey}`);
                
                if (cachedResponse) {
                    meta.log.info(`IDEMPOTENCY: Returning cached response`);
                    
                    set.status = 201
                    set.headers['x-idempotency-cache'] = 'HIT';
                    set.headers['x-idempotency-key'] = meta.idempotencyKey
                    
                    return JSON.parse(cachedResponse);
                }
            }
        })
```

#### 📁 File: /src/apps/barang/barang.routes.ts

```javascript
import { BarangBodySchema, BarangResponseSchema } from "./barang.schema";
import { BaseResponseSchema } from "../../common/schemas/response.schema";
import Elysia, { t } from "elysia";
import { barangHandler } from "./barang.handler";
import { jwtMiddleware } from "../../common/middlewares/jwt.middleware";
import { rateLimiter } from "../../common/middlewares/rate-limit.middleware";
import { idempotencyMiddleware } from "../../common/middlewares/idempotency.middleware";
import { IdempotencyHeaderSchema } from "../../common/schemas/idempotency.schema";

export const barangRoute = (app: Elysia) => {
    return app
        .group("/barang", (group) =>
            group
                .use(jwtMiddleware)
                .use(rateLimiter("barang", 60, 60))
                .use(idempotencyMiddleware)
                .get("/", barangHandler.getAllBarangHandler, {
                    detail: {
                        tags: ["Barang"],
                        summary: "Get All Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(t.Array(BarangResponseSchema))
                    }
                })
                .get("/:uuid", barangHandler.getBarangByUuidHandler, {
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Get Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .post("/", barangHandler.createBarangHandler, {
                    roles: ["super_admin"],
                    body: BarangBodySchema,
                    headers: IdempotencyHeaderSchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Create Data Barang"
                    },
                    response: {
                        201: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .put("/:uuid", barangHandler.updateBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    body: BarangBodySchema,
                    detail: {
                        tags: ["Barang"],
                        summary: "Update Data Barang"
                    },
                    response: {
                        200: BaseResponseSchema(BarangResponseSchema)
                    }
                })
                .delete("/:uuid", barangHandler.deleteBarangHandler, {
                    roles: ["super_admin"],
                    params: t.Object({
                        uuid: t.String({ format: 'uuid' })
                    }),
                    detail: {
                        tags: ["Barang"],
                        summary: "Delete Data Barang"
                    }
                })
        );
};
```

#### 📁 File: /src/apps/barang/barang.service.ts

```javascript
import { BadRequestError, NotFoundError } from "../../common/errors/app.error";
import { RequestMeta } from "../../common/interfaces/context.interface";
import { barangRepository } from "./barang.repository";

export const barangService = {
    getAllBarangService: async (meta: RequestMeta) => {
        meta.log.info("SERVICE: barangService.getAllBarangService called")
        const data = await barangRepository.getAllBarangRepository()
        return data
    },
    getBarangByUuidService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info({ uuid }, "SERVICE: barangService.getBarangByUuidService called")
        const data = await barangRepository.getBarangByUuidRepository(uuid)

        if (!data) {
            throw new NotFoundError
        }

        return data
    },
    createBarangService: async (data: any, meta: RequestMeta) => {
        meta.log.info(data, "SERVICE: barangService.createBarangService called")
        const uuid = crypto.randomUUID()
        data.uuid = uuid
        data.idempotencyKey = meta.idempotencyKey

        const created = await barangRepository.createBarangRepository(data, meta)

        if (!created || created[0].affectedRows == 0) {
            throw new BadRequestError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    updateBarangService: async (uuid: string, data: any, meta: RequestMeta) => {
        meta.log.info({ uuid, data }, "SERVICE: barangService.updateBarangService called")
        const updated = await barangRepository.updateBarangRepository(uuid, data, meta)

        if (!updated || updated[0].affectedRows == 0) {
            throw new NotFoundError
        }

        return await barangRepository.getBarangByUuidRepository(uuid)
    },
    deleteBarangService: async (uuid: string, meta: RequestMeta) => {
        meta.log.info({ uuid }, "SERVICE: barangService.deleteBarangService called")
        const deleted = await barangRepository.deleteBarangRepository(uuid, meta)

        if (!deleted || deleted[0].affectedRows == 0) {
            throw new NotFoundError
        }
    }
}
```

#### 📁 File: /src/apps/barang/barang.handler.ts

```javascript
import { cache } from "../../common/config/storage/redis.config";
import { ApiResponseUtil } from "../../common/utils/response.util";
import { barangService } from "./barang.service";

export const barangHandler = {
    getAllBarangHandler: async ({ meta }: any) => {
        meta.log.info("HANDLER: barangHandler.getAllBarangHandler hit")
        const data = await barangService.getAllBarangService(meta)

        return ApiResponseUtil.success({
            message: "Get All Data Success",
            data
        })
    },
    getBarangByUuidHandler: async ({ params, meta }: any) => {
        meta.log.info("HANDLER: barangHandler.getBarangByUuidHandler hit")
        const data = await barangService.getBarangByUuidService(params.uuid, meta);

        return ApiResponseUtil.success({
            message: "Get Data Success",
            data
        })
    },
    createBarangHandler: async ({ body, meta, request: { headers }, set }: any) => {
        meta.log.info("HANDLER: barangHandler.createBarangHandler hit")
        const created = await barangService.createBarangService(body, meta)
        set.status = 201

        const response = ApiResponseUtil.success({
            message: "Create Data Success",
            data: created
        })

        const idmpKey = headers.get("x-idempotency-key");
        if (idmpKey) {
            await cache.set(`idmp:${idmpKey}`, JSON.stringify(response), 'EX', 1800);
        }

        return response
    },
    updateBarangHandler: async ({ params, body, meta, set }: any) => {
        meta.log.info("HANDLER: barangHandler.updateBarangHandler hit")
        const updated = await barangService.updateBarangService(params.uuid, body, meta)
        set.status = 200

        return ApiResponseUtil.success({
            message: "Update Data Success",
            data: updated
        })
    },
    deleteBarangHandler: async ({ params, meta, set }: any) => {
        meta.log.info("HANDLER: barangHandler.deleteBarangHandler hit")
        await barangService.deleteBarangService(params.uuid, meta)
        set.status = 204
    }
}
```












16\. Menambahkan CORS, Payload Limit, Helmet, Sanitization (XSS Prevention), dan Not Found Route
---------------------------------------
```plaintext
src/
├── apps/
│   |── audit/
│   |   └── audit.model.ts
│   |── auth/
│   |   |── role/
│   |   |   └── role.model.ts
│   |   |── token/
│   |   |   |── token.model.ts
│   |   |   └── token.repository.ts
│   |   |── user/
│   |   |   |── user.handler.ts
│   |   |   |── user.model.ts
│   |   |   |── user.repository.ts
│   |   |   |── user.route.ts
│   |   |   |── user.schema.ts
│   |   |   └── user.service.ts
│   |   └── user-role/
│   |       |── user-role.model.ts
│   |       └── user-role.repository.ts
│   └── barang/
│       |── barang.handler.ts
│       |── barang.model.ts
│       |── barang.route.ts
│       |── barang.schema.ts
│       |── barang.repository.ts
│       └── barang.service.ts
├── common/
│   |── config/
│   |   |── auth/
│   |   |   └── jwt.config.ts
│   |   |── database/
│   |   |   |── database.config.ts
│   |   |   └── seed.ts
│   |   |── logging/
│   |   |   └── logging.config.ts
│   |   └── storage/
│   |       └── redis.config.ts
│   |── errors/
│   |   └── app.error.ts
│   |── middlewares/
│   |   |── jwt.middleware.ts
│   |   |── error.middleware.ts
│   |   |── logging.middleware.ts
│   |   |── rate-limit.middleware.ts
│   |   └── sanitizer.middleware.ts (+)
│   |── schemas/
│   |   └── response.schema.ts
│   |── security/ (+)
│   |   └── app.security.ts (+)
│   |── interfaces/
│   |   └── context.inteface.ts
│   └── utils/
│       |── app.util.ts
│       |── response.util.ts
│       └── security.util.ts (+)
├── routes/
│   └── index.ts
└── index.ts (Main file)
.env
drizzle.config.ts
package.json
```

Keamanan web bukan hanya tentang siapa yang login, tapi juga tentang bagaimana server memproses data dan berinteraksi dengan browser.

Pertama-tama install cors dan helmetnya

```bash
bun add @elysiajs/cors elysia-helmet isomorphic-dompurify
```

### A. XSS Prevention (Sanitizer)

*Cross-Site Scripting (XSS)* terjadi ketika user mengirimkan kode JavaScript berbahaya melalui input. `isomorphic-dompurify` akan membersihkan input tersebut sebelum masuk ke database.

#### 📁 File: /src/common/utils/security.util.ts

Fungsi ini secara rekursif akan memeriksa string, array, maupun objek untuk memastikan tidak ada tag HTML atau skrip yang lolos.

```typescript
import DOMPurify from 'isomorphic-dompurify';

export const SecurityUtil = {
    sanitizeData: (data: any): any => {
        if (typeof data === 'string') {
            return DOMPurify.sanitize(data, {
                ALLOWED_TAGS: [],
                KEEP_CONTENT: true
            });
        }
        if (Array.isArray(data)) {
            return data.map(item => SecurityUtil.sanitizeData(item));
        }
        if (typeof data === 'object' && data !== null) {
            const cleanObj: any = {};
            for (const key in data) {
                cleanObj[key] = SecurityUtil.sanitizeData(data[key]);
            }
            return cleanObj;
        }
        return data;
    }
};
```

#### 📁 File: /src/common/middlewares/sanitizer.middleware.ts

Middleware ini otomatis bekerja pada setiap request POST dan PUT. Ia bertindak sebagai "filter air" yang memastikan data yang masuk ke Handler sudah bersih.

```typescript
import { Elysia } from 'elysia';
import { SecurityUtil } from '../utils/security.util';

export const sanitizerMiddleware = (app: Elysia) =>
    app.onBeforeHandle(({ body, request }) => {
        if (['POST', 'PUT'].includes(request.method) && body) {
            const cleanBody = SecurityUtil.sanitizeData(body);
            Object.assign(body, cleanBody);
        }
    });
```

### B. Security Headers & Payload Control

#### 📁 File: /src/common/security/app.security.ts

Di sini kita menggabungkan tiga kekuatan:

1. **CORS**: Membatasi domain mana yang boleh memanggil API (misal: hanya domain frontend Anda).

2. **Helmet**: Menambahkan header keamanan standar industri (seperti X-Content-Type-Options, Content-Security-Policy).

3. **Payload Limit**: Membatasi ukuran body request (dalam kode Anda disetel 1MB). Ini sangat penting untuk mencegah user mengirimkan data raksasa yang bisa membuat server hang.

```typescript
import cors from "@elysiajs/cors";
import Elysia from "elysia";
import { helmet } from "elysia-helmet";
import { sanitizerMiddleware } from "../middlewares/sanitizer.middleware";

export const securityPlugin = (app: Elysia) =>
    app
        .all("*", ({ set }) => {
            set.status = 404;
            return {
                success: false,
                code: "NOT_FOUND",
                message: `Not Found`
            };
        })
        .use(cors({
            origin: Bun.env.CORS_ORIGIN,
            methods: ['GET', 'POST', 'PUT', 'DELETE'],
            allowedHeaders: ['Content-Type', 'Authorization'],
            credentials: true,
        }))
        .use(helmet({
            contentSecurityPolicy: {
                directives: {
                    defaultSrc: ["'self'"],
                    scriptSrc: ["'self'", "'unsafe-inline'"],
                    objectSrc: ["'none'"],
                    upgradeInsecureRequests: [],
                },
            },
            hidePoweredBy: true,
        }))
        .use(sanitizerMiddleware)

export const elysiaSecuritySetting = {
    serve: {
        maxRequestBodySize: 1024 * 1024 * 1
    }
}
```

#### 📁 File: /src/index.ts (Main file)

Perhatikan bahwa *elysiaSecuritySetting* dipasang langsung di konstruktor *new Elysia()*. Ini karena batas payload harus ditentukan di level core sebelum middleware lain berjalan.

```typescript
import { Elysia } from "elysia";
import { apiRoutes } from "./routes";
import { checkDbConnection, db } from "./common/config/database/database.config";
import { errorMiddleware } from "./common/middlewares/error.middleware";
import swagger from "@elysiajs/swagger";
import { appLogger } from "./common/config/logging/logging.config";
import { logMiddleware } from "./common/middlewares/logging.middleware";
import { jwtPlugin } from "./common/config/auth/jwt.config";
import { cache, checkRedisConnection } from "./common/config/storage/redis.config";
import { rateLimiter } from "./common/middlewares/rate-limit.middleware";
import { elysiaSecuritySetting, securityPlugin } from "./common/security/app.security";

const app = new 
    Elysia(elysiaSecuritySetting)
    .use(securityPlugin)
    .use(swagger({
        path: '/docs',
        documentation: {
            info: {
                title: 'Backend API Barang Documentation',
                version: '1.0.0',
                description: 'Dokumentasi lengkap untuk manajemen data barang'
            },
            components: {
                securitySchemes: {
                    BearerAuth: {
                        type: 'http',
                        scheme: 'bearer',
                        bearerFormat: 'JWT'
                    }
                }
            }
        },
    }))
    .use(rateLimiter("app", 80, 60))
    .use(jwtPlugin)
    .use(logMiddleware)
    .use(errorMiddleware)
    .use(apiRoutes)

const shutdown = async () => {
    appLogger.info(`APPLICATION: Graceful shutdown START`)

    await app.stop()
    appLogger.info(`APPLICATION: Request handler stoped`)

    await db.$client.end();
    appLogger.info(`DATABASE: End connection`)

    cache.close();
    appLogger.info(`REDIS: End connection`)

    process.exit(0);
};

const startServer = async () => {
    await checkDbConnection();

    await checkRedisConnection();

    app
        .listen(Number(Bun.env.PORT), (server) => {
            appLogger.info(`APPLICATION: Running on http://${server?.hostname}:${server?.port}`)
        });
}

startServer();

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
```