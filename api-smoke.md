# API smoke test checklist
- GET `/` returns API name and running status.
- GET `/health` reports database status.
- GET `/api/products` returns active products.
- POST `/api/orders` with invalid email returns 400.
- POST `/api/orders` with unavailable product returns 404.
- POST `/api/admin/login` with wrong credentials returns 401.
- Admin endpoints without a valid bearer token return 401.
