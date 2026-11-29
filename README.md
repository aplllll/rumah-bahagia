# Rumah Bahagia — Kasir Mewah (v3)

## Keamanan Password Admin di Supabase
- Jangan pernah menaruh password admin langsung di kode HTML/JS (`index.html`), karena kode frontend bisa dilihat siapa saja di browser.
- Buat akun admin di **Supabase Dashboard -> Authentication -> Users** (gunakan password kuat minimal 12+ karakter, kombinasi huruf besar/kecil, angka, dan simbol).
- Supabase Auth menyimpan hash password secara aman di server (bcrypt/argon2) dan memvalidasi sesi token secara terenkripsi.
- Aktifkan RLS (*Row Level Security*) agar hanya role `authenticated` (admin yang sudah login) yang bisa mengubah/menghapus menu dan memperbarui status pesanan.
- Pastikan **Leaked Password Protection** aktif di pengaturan Auth Supabase serta gunakan HTTPS (bawaan Vercel).
