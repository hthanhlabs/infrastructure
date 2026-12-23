# infrastructure

Hạ tầng dùng chung của hệ thống tuyển sinh. Hiện có: PostgreSQL.

TODO: redis, rabbitmq, nginx, monitoring, efk.

## Chạy PostgreSQL

```bash
docker network create microservices-network   # một lần; bỏ qua nếu đã có
cd postgres
cp .env.example .env && chmod 600 .env        # điền mật khẩu
docker compose up -d --wait
```

Tạo mật khẩu: `openssl rand -hex 24` (mỗi biến một giá trị; tránh ký tự `$`).

## Database được tạo

`auth`, `program`, `applicant`, `application`, `document`, `review`, `notification`: database `<tên>_db`, role `<tên>_user`.

Service kết nối trong network bằng `jdbc:postgresql://postgres:5432/<tên>_db`. Từ máy cá nhân vào VPS:

```bash
ssh -L 5433:127.0.0.1:5433 <user>@<vps>
```

## Lưu ý

- Script trong `init/` chỉ tự chạy khi volume **còn trống**.
- Volume đã có dữ liệu: `docker compose up -d`, rồi `docker compose exec postgres bash /docker-entrypoint-initdb.d/01-init-databases.sh`.
- Chạy lại script **không** đổi mật khẩu role đã tồn tại; dùng `ALTER ROLE`.
- Compose project này tên `admission-postgres` nên dùng volume **mới**. Nếu đang có dữ liệu ở compose cũ, hãy backup bằng `pg_dumpall` trước khi chuyển.
- Không chạy `docker compose down -v` trên VPS: lệnh này xóa dữ liệu.
- TODO: backup định kỳ.
