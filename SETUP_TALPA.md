# Quick Setup for Talpa Search Feature

Follow these steps to enable the Talpa book search feature:

## 1. Install Dependencies

```bash
bundle install
```

## 2. Set Up Environment Variables

Create a `.env` file in the root directory:

```bash
cp .env.example .env
```

Then edit `.env` and add your Talpa API key:

```env
TALPA_API_KEY=your_actual_api_key_here
```

> **Note**: Get your API key from the Talpa API service at https://talpa.dev

## 3. Restart Your Server

```bash
bin/rails server
```

## 4. Test the Feature

1. Log in to your application
2. Navigate to a reading challenge
3. Click "Add Book" or similar
4. You should now see:
   - A search field for searching books by title or author
   - An option to enter book details manually
   - When you search, results appear in a table
   - Clicking "Select" on a result populates the book form

## Troubleshooting

### "API key not configured" error
- Make sure `.env` file exists
- Verify `TALPA_API_KEY` is set in `.env`
- Restart the Rails server after changing `.env`

### Search returns no results
- Verify your API key is valid
- Check that the Talpa API service is accessible
- Try a different search term (e.g., "Hampton Sides", "The Martian")

### JavaScript not working
- Clear your browser cache
- Check browser console for errors
- Verify `app/javascript/controllers/book_search_controller.js` is loaded

## Development Notes

- The search results show rank, title, work ID, and ISBNs
- Users can still manually enter book details if preferred
- The form allows editing all fields after selecting a book from search results
