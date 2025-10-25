# Testing Guide: Talpa Book Search Feature (via LibraryThing)

## Prerequisites

Before testing, ensure:

1. ✅ `bundle install` has been run
2. ✅ `.env` file exists with valid `LIBRARYTHING_API_TOKEN`
3. ✅ Rails server is running
4. ✅ You're logged in to the application
5. ✅ You have access to a reading challenge

## Test Scenarios

### 1. Basic Search Functionality

**Steps:**

1. Navigate to a challenge
2. Click "Add Book" or equivalent
3. Enter "Hampton Sides" in the search field
4. Click "Search" or press Enter

**Expected Result:**

- Search button shows "Searching..." briefly
- Results table appears with multiple books
- Each row shows: rank, title, work ID, ISBNs, and Select button
- Result info shows "Showing X of Y results"

### 1b. Natural Language Search

**Steps:**

1. Enter "astronaut stranded on mars" in the search field
2. Click "Search"

**Expected Result:**

- Results include "The Martian" and similar books
- LibraryThing's natural language processing returns relevant results

### 2. Book Selection

**Steps:**
1. Perform a search (as above)
2. Click "Select" on any book result

**Expected Result:**
- Title field is populated with the selected book's title
- Manual entry form becomes visible (if hidden)
- Page scrolls to the form
- Author field receives focus
- User can edit/complete remaining fields

### 3. Manual Entry Toggle

**Steps:**
1. On the add book page, click "Enter Book Details Manually"

**Expected Result:**
- Manual entry form becomes visible
- Form contains all fields: title, author, pages, description, URL, completion date

### 4. Search with No Results

**Steps:**
1. Enter "xyzabc123nonsense" in search field
2. Click "Search"

**Expected Result:**
- Message appears: "No results found. Try a different search or enter book details manually."
- Link to manual entry is provided

### 5. Empty Search Query

**Steps:**
1. Leave search field empty
2. Click "Search"

**Expected Result:**
- Error message: "Please enter a search term"
- No API request is made

### 6. API Error Handling

**Steps:**

1. Stop the server
2. Edit `.env` and set `LIBRARYTHING_API_TOKEN=invalid_token`
3. Restart server
4. Perform a search

**Expected Result:**

- Error message appears: "API token does not exist or is deleted"
- Manual entry option remains available

### 6b. Rate Limiting Test

**Steps:**

1. Perform many searches rapidly in succession

**Expected Result:**

- If rate limit is hit, error appears: "Rate limit exceeded. Please try again in a few moments."
- This is LibraryThing error code 102

### 6c. Daily Quota Test

**Expected Result (if quota exceeded):**

- Error message: "Daily API quota exceeded. Please try again tomorrow."
- This is LibraryThing error code 101

### 7. Form Submission After Selection

**Steps:**
1. Search for and select a book
2. Fill in author: "Hampton Sides"
3. Fill in pages: "432"
4. Optionally add description, URL, completion date
5. Click "Add Book"

**Expected Result:**
- Book is created successfully
- Redirects to book detail page
- All fields are saved correctly

### 8. Edit Book After Creation

**Steps:**
1. Create a book using search + selection
2. Navigate to the book's detail page
3. Click "Edit"

**Expected Result:**
- Edit form shows all previously entered data
- All fields remain editable
- User can update any information

### 9. Mobile Responsiveness

**Steps:**
1. Open add book page on mobile device or narrow browser window
2. Perform a search

**Expected Result:**
- Search interface adapts to screen size
- Results table is readable
- Select buttons are easily tappable

### 10. Keyboard Navigation

**Steps:**
1. Focus on search field
2. Type a query
3. Press Enter (instead of clicking Search)

**Expected Result:**
- Search executes
- Results appear as with clicking the button

## Edge Cases to Test

### Multiple Searches
- Perform multiple searches in succession
- Results should replace previous results
- No duplicate results or UI glitches

### Special Characters
- Search for titles with special characters (e.g., "The Cat & the Hat")
- Should handle properly

### Long Titles
- Select books with very long titles
- Title field should display and save correctly

### Network Timeout
- If API is slow, ensure loading state is shown
- Timeout errors are handled gracefully

## Validation Checks

After implementing, verify:

- ✅ No JavaScript console errors
- ✅ No Rails server errors in logs
- ✅ Forms validate correctly (required fields)
- ✅ CSRF tokens are included in AJAX requests
- ✅ API key is never exposed in browser network tab
- ✅ Styling matches the rest of the application
- ✅ All existing book creation functionality still works

## Performance Checks

- Search response time: Should be < 5 seconds
- Results rendering: Should be instantaneous after API response
- Form population: Should be immediate on selection

## Browser Compatibility

Test in:
- ✅ Chrome/Edge (latest)
- ✅ Firefox (latest)
- ✅ Safari (latest)
- ✅ Mobile Safari (iOS)
- ✅ Chrome Mobile (Android)

## Security Verification

1. **Inspect Network Tab**: Verify API token is NOT sent to client (only query params to Rails server)
2. **Check .gitignore**: Ensure `.env` is listed
3. **CSRF Protection**: Verify AJAX requests include CSRF token
4. **Input Sanitization**: HTML in results is properly escaped
5. **LibraryThing Token**: Verify token is only used server-side in TalpaApiService

## Additional LibraryThing-Specific Tests

### Search Capabilities

Test the natural language capabilities:

- "astronaut stranded on mars" → Should find "The Martian"
- "1980s teen movies" → Should find relevant movies (LibraryThing searches books, music, AND movies)
- Author names: "Hampton Sides" → Should return all books by this author

### API Limits

- Maximum 50 results per request (test with `limit=100`, should cap at 50)
- Pagination works correctly with multiple pages
- Caching: Identical searches should be fast (LibraryThing caches by default)

## Rollback Plan

If issues occur:

1. Remove the search section from `app/views/books/new.html.erb`
2. Keep manual form visible by default
3. Comment out `search_talpa` route
4. Feature gracefully degrades to manual entry only

## Success Criteria

✅ Users can search for books by title or author
✅ Search results display in a clear, readable table
✅ Selecting a result populates the form
✅ All fields remain editable after selection
✅ Manual entry is still available as fallback
✅ Error handling works for all scenarios
✅ No security vulnerabilities introduced
✅ Performance is acceptable
✅ Mobile experience is good
