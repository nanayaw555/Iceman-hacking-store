# ICEMAN EFOOTBALL STORE — expanded source project

This ZIP contains a real multi-part application source scaffold:
- `mobile/`: Flutter Android customer app with catalogue API integration, categories, search, product details and cart UI.
- `server/`: Express API with product listing, order creation, admin login, product management, uploads and order listing.
- `admin/`: React/Vite admin sign-in and order dashboard.
- `assets/`: generated dark-neon graphic assets.
- `docs/`: deployment, security and integration notes.

## Important truth
This is a substantial working foundation, but it is not yet a finished production commerce platform. MTN MoMo automatic verification, AI API integration, customer authentication, private object storage, signed download links, and complete product CRUD UI still require real provider credentials and final integration/testing. No payment should be accepted until payment verification is implemented.

## Phone-only workflow
1. Extract this ZIP on Android using ZArchiver.
2. Upload the project to a private GitHub repository.
3. Deploy `server/` to a Node.js host; set Root Directory `server`, Build `npm install`, Start `npm start`.
4. Create PostgreSQL and run `server/db/schema.sql`.
5. Configure environment variables using `server/.env.example`.
6. Deploy `admin/` as a static site with build command `npm install && npm run build`, publish directory `dist`, and `VITE_API_URL` set to the API HTTPS URL.
7. Build `mobile/` using a trusted cloud Flutter builder; set API URL using `--dart-define=API_BASE_URL=https://YOUR-API`.
8. Test with sample products and test payments before launch.

Never commit secrets or payment credentials to GitHub or put them in the Android app.
