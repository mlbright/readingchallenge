# Talpa Book Search Integration (via LibraryThing API)

This feature allows users to search for books using the Talpa search engine through LibraryThing's API when adding books to a reading challenge, instead of manually entering all book details.

## Setup

1. **Install the dotenv gem** (if not already installed):

   ```bash
   bundle install
   ```

2. **Get a LibraryThing API token**:

   - Visit <https://www.librarything.com/services/keys.php> to obtain an API token
   - The Talpa search API (accessed via LibraryThing) provides book metadata including titles, ISBNs, UPCs, and work IDs
   - Note: LibraryThing searches books, music, and movies

3. **Configure the API token**:

   - Copy `.env.example` to `.env`:

     ```bash
     cp .env.example .env
     ```

   - Edit `.env` and add your API token:

     ```env
     LIBRARYTHING_API_TOKEN=your_actual_api_token_here
     ```

4. **Restart your Rails server** to load the environment variables

## How It Works

### User Flow

1. **Navigate to Add Book**: When adding a book to a challenge, users see a search interface
2. **Search**: Enter a book title or author name in the search field
3. **Review Results**: Search results are displayed in a table showing:
   - Rank
   - Title
   - Work ID
   - ISBNs
   - Select button
4. **Select Book**: Click "Select" on the desired book to populate the form
5. **Edit Details**: The book title is pre-filled; users can:
   - Add the author name
   - Enter page count
   - Add description
   - Set completion date
   - Add a URL
6. **Submit**: Save the book with the selected and edited details

### Alternative: Manual Entry

Users can also skip the search and manually enter all book details by clicking "Enter Book Details Manually".

## Technical Implementation

### Files Created/Modified

- **Service**: `app/services/talpa_api_service.rb` - Handles API requests to Talpa
- **Controller**: `app/controllers/books_controller.rb` - Added `search_talpa` action
- **View**: `app/views/books/new.html.erb` - Added search interface
- **JavaScript**: `app/javascript/controllers/book_search_controller.js` - Stimulus controller for search interaction
- **Styles**: `app/assets/stylesheets/application.css` - Added search UI styles
- **Routes**: `config/routes.rb` - Added POST route for search
- **Config**: `.env.example` - Environment variable template

### API Endpoint

**POST** `/challenges/:challenge_id/books/search_talpa`

**Request Body**:

```json
{
  "query": "Hampton Sides",
  "page": 1,
  "limit": 20
}
```

**Response**: Returns LibraryThing Talpa API response with book results

**Example API URL**:
```
https://www.librarything.com/api/talpa.php?search=Hampton+Sides&token=YOUR_TOKEN&page=1&limit=20
```

### Error Handling

The integration handles various error scenarios:

- Missing API token (code 2)
- Invalid API token
- Daily quota exceeded (code 101)
- Rate limiting (code 102)
- High demand on service (code 999)
- Network timeouts
- Empty search queries
- No results found
- Offensive content warnings
- Self-harm warnings (stops results)

## Customization

### Adjust Search Results

Modify `TalpaApiService#search` parameters:

- `page`: Page number for pagination
- `limit`: Number of results per page (default: 20, max: 50)

### Customize Result Display

Edit `app/javascript/controllers/book_search_controller.js`:

- `createResultRow()`: Customize table row HTML
- `displayResults()`: Modify how results are rendered

### Styling

Search interface styles are in `app/assets/stylesheets/application.css`:

- `.search-section`: Main search container
- `.search-results-table`: Results table styles
- `.manual-entry-form`: Manual entry form styles

## Security Notes

- The `.env` file is gitignored to prevent exposing API tokens
- API requests include CSRF tokens for security
- API token is stored server-side and never exposed to the client
- Input is sanitized before making API requests

## LibraryThing API Limits

- Maximum 50 results per page
- Rate limiting applies (error code 102)
- Daily quota limits (error code 101)
- Results are cached by default (use `nocaching=1` to disable)
