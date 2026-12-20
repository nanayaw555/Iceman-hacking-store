# Backend deployment outline

- Create a Web Service from the private GitHub repository.
- Root directory: `server`
- Runtime: Node
- Build command: `npm install`
- Start command: `npm start`
- Add `DATABASE_URL`, `PGSSL`, `JWT_SECRET`, `ADMIN_EMAIL`, `ADMIN_PASSWORD_HASH`, `UPLOAD_DIR`, `MAX_UPLOAD_MB`.
- Use persistent/private object storage for paid digital files. The included local upload directory is not suitable for durable production file delivery on ephemeral hosting.
- Health endpoint: `/health`
- Public catalogue: `/api/products`
- Order creation: `POST /api/orders`
- Admin login: `POST /api/admin/login`
