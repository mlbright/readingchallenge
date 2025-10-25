# Talpa Book Search Integration

This feature allows users to search for books using the Talpa API when adding books to a reading challenge, instead of manually entering all book details.

## Setup

1. **Install the dotenv gem** (if not already installed):
   ```bash
   bundle install
   ```

2. **Get a Talpa API key**:
   - Visit https://talpa.dev to obtain an API key
   - The Talpa API provides book metadata including titles, authors, ISBNs, and work IDs

3. **Configure the API key**:
   - Copy `.env.example` to `.env`:
     ```bash
     cp .env.example .env
     ```
   - Edit `.env` and add your API key:
     ```
     TALPA_API_KEY=your_actual_api_key_here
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

**Response**: Returns Talpa API response with book results

### Error Handling

The integration handles various error scenarios:
- Missing API key
- Invalid API key
- Rate limiting
- Network timeouts
- Empty search queries
- No results found

## Customization

### Adjust Search Results

Modify `TalpaApiService#search` parameters:
- `page`: Page number for pagination
- `limit`: Number of results per page (default: 20)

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

- The `.env` file is gitignored to prevent exposing API keys
- API requests include CSRF tokens for security
- API key is stored server-side and never exposed to the client
- Input is sanitized before making API requests
