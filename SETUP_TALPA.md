# Quick Setup for Talpa Search Feature (via LibraryThing)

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

Then edit `.env` and add your LibraryThing API token:

```env
LIBRARYTHING_API_TOKEN=your_actual_api_token_here
```

> **Note**: Get your API token from LibraryThing at <https://www.librarything.com/services/keys.php>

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

### "API token not configured" error

- Make sure `.env` file exists
- Verify `LIBRARYTHING_API_TOKEN` is set in `.env`
- Restart the Rails server after changing `.env`

### Search returns no results

- Verify your API token is valid at <https://www.librarything.com/services/keys.php>
- Check that the LibraryThing API service is accessible
- Try a different search term (e.g., "Hampton Sides", "The Martian", "astronaut stranded on mars")

### "Daily API quota exceeded" error

- LibraryThing has daily usage limits (error code 101)
- Wait until the next day or contact LibraryThing for quota increase

### "Rate limit exceeded" error

- You're making requests too quickly (error code 102)
- Wait a few moments before searching again

### JavaScript not working
- Clear your browser cache
- Check browser console for errors
- Verify `app/javascript/controllers/book_search_controller.js` is loaded

## Development Notes

- The search results show rank, title, work ID, and ISBNs
- Users can still manually enter book details if preferred
- The form allows editing all fields after selecting a book from search results
