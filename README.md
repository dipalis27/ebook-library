# Digital Ebook Library

Assignment implementation for Sagar Fab International Company. The project contains:

- `backend/` - Ruby on Rails API for ebook upload, metadata, listing, search, download, and deletion.
- `mobile/` - Flutter app with a bookshelf-style library UI, upload flow, search/filter/sort, PDF reader, download, and delete confirmation.

## Tech Stack

- Ruby 3.3, Rails 7.1 API mode
- SQLite and Active Storage local disk storage
- Flutter 3.x
- `http`, `file_picker`, `syncfusion_flutter_pdfviewer`, `path_provider`, `open_filex`
- Rails Minitest request tests and Flutter widget tests

Local tools used during verification on this machine:

- Ruby `3.3.11` from Homebrew at `/opt/homebrew/opt/ruby@3.3/bin`
- Flutter `3.44.4`

## Features

- Upload PDF and EPUB files, with a 25 MB validation limit.
- Store title, author, file type, file size, original file name, and upload date.
- Browse all ebooks in a visual shelf layout.
- Debounced search by title, author, and original file name.
- Filter by file type and sort by recent, title, or author.
- Read PDF files in app with zoom controls.
- Download ebooks from the API.
- Confirm before deleting and refresh the library immediately.
- Empty, loading, error, upload failure, no-results, and delete states.

## Run the Rails Backend

From `ebook-library/backend`:

```bash
export PATH="/opt/homebrew/opt/ruby@3.3/bin:$PATH" # macOS/Homebrew, if needed
bundle install
bin/rails db:prepare
bin/rails server
```

The API runs at `http://localhost:3000`.

If local Ruby is not available, use the Dockerfile from `ebook-library`:

```bash
docker compose up --build backend
```

## Run the Flutter App

From `ebook-library/mobile`:

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://localhost:3000/api
```

For Android emulators, use the host bridge:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

For Chrome/web:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
```

## API Overview

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `GET` | `/api/ebooks` | List ebooks |
| `POST` | `/api/ebooks` | Upload an ebook multipart form with `file`, `title`, `author` |
| `GET` | `/api/ebooks/:id` | Show one ebook |
| `GET` | `/api/ebooks/:id/download` | Download ebook file |
| `DELETE` | `/api/ebooks/:id` | Delete ebook |
| `GET` | `/api/ebooks/search?q=keyword` | Search by title, author, or file name |

Optional query parameters:

- `sort=title|author`
- `file_type=PDF|EPUB`

## Run Tests

Backend:

```bash
cd ebook-library/backend
export PATH="/opt/homebrew/opt/ruby@3.3/bin:$PATH" # macOS/Homebrew, if needed
bundle exec rails test
```

Frontend:

```bash
cd ebook-library/mobile
flutter test
```

## Manual Testing Checklist

- Start the Rails backend and verify `GET /up` returns `{"status":"ok"}`.
- Open the Flutter app and confirm the empty shelf state appears.
- Upload a small PDF with a title and author.
- Confirm the ebook appears on the shelf with title, author, file type, file size, and upload date.
- Search by title, author, and file name.
- Try a no-result search and confirm the no-results state appears.
- Open a PDF and verify the reader loads with zoom controls.
- Download the ebook and confirm a success message appears.
- Delete an ebook, cancel once, then confirm deletion.
- Try uploading an unsupported file or a file larger than 25 MB and confirm an error is shown.

## AI Tool Usage

AI assistance was used as a development partner for:

- Breaking down the assignment into backend, frontend, test, and documentation work.
- Drafting the Rails API structure, validations, serializer, and request tests.
- Drafting the Flutter bookshelf UI, API client, reader screen, and widget tests.
- Reviewing edge cases from the brief: empty state, upload errors, no search results, delete confirmation, and local setup clarity.

Manually reviewed and adjusted:

- API endpoint shape and response payloads.
- Active Storage validation behavior and file metadata handling.
- Flutter state handling for loading, error, search debounce, filtering, and deletion.
- README setup instructions, manual checklist, known limitations, and assignment alignment.

Rejected or corrected:

- A pure CRUD-only UI approach, because the assignment values product thinking and a bookshelf-style experience.
- Hardcoded app-only paths for downloads, replaced with `path_provider`.
- Reader support claims for EPUB; the app supports PDF reading and documents EPUB reading as a limitation.

## Known Limitations

- PDF reading is supported in app. EPUB files can be uploaded, searched, downloaded, and deleted, but EPUB reading is not implemented.
- Cover extraction is represented by generated cover-style cards rather than parsing embedded PDF/EPUB covers.
- Last-read position is modeled on the backend but not yet persisted from the Flutter reader.
- Authentication is intentionally omitted because the brief describes a single-user local library.

## Screenshots

Add screenshots or a short demo video after running locally:

- Ebook upload
- Library shelf
- Search/no-results state
- PDF reader
- Download success
- Delete confirmation
