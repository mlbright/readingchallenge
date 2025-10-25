# LibraryThing API Integration - Quick Reference

## API Endpoint

```text
https://www.librarything.com/api/talpa.php
```

## Authentication

```text
token=YOUR_TOKEN
```

- **Method**: Query parameter
- **Parameter**: `token=YOUR_TOKEN`
- **Environment Variable**: `LIBRARYTHING_API_TOKEN`

## Request Parameters

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| `search` | Yes* | - | Search query string |
| `query_id` | Yes* | - | Query ID from previous search (alternative to search) |
| `token` | Yes | - | Your LibraryThing API token |
| `page` | No | 1 | Page number (starts at 1) |
| `limit` | No | 20 | Results per page (max 50) |
| `nocaching` | No | 0 | Set to 1 to disable caching |

*Either `search` or `query_id` must be provided

## Example Requests

### Basic Search

```
https://www.librarything.com/api/talpa.php?search=Hampton+Sides&token=YOUR_TOKEN
```

### Natural Language Search

```
https://www.librarything.com/api/talpa.php?search=astronaut+stranded+on+mars&token=YOUR_TOKEN
```

### With Pagination

```text
https://www.librarything.com/api/talpa.php?search=Hampton+Sides&token=YOUR_TOKEN&page=2&limit=50
```

## Response Structure

```json
{
  "request": {
    "query": "Hampton Sides",
    "page": 1,
    "limit": 20
  },
  "response": {
    "query_id": "unique-id",
    "results": 200,
    "pages": 10,
    "searchtook": 4.58,
    "version": "1.0",
    "resultlist": [
      {
        "rank": 1,
        "title": "Book Title",
        "work_id": 216704,
        "score": 43472.46,
        "isbns": ["9780385495653"],
        "upcs": []
      }
    ],
    "warnings": []
  }
}
```

## Error Codes

| Code | Meaning | Our Error Message |
|------|---------|-------------------|
| 2 | Token doesn't exist or deleted | "API token does not exist or is deleted" |
| 101 | Daily quota exceeded | "Daily API quota exceeded. Please try again tomorrow." |
| 102 | Rate limit exceeded | "Rate limit exceeded. Please try again in a few moments." |
| 201 | Problem returning events | "API error: Problem returning events" |
| 999 | High demand | "Search service is experiencing high demand. Please try again." |

## Warning Reasons

| Reason | Level | Stop? | Description |
|--------|-------|-------|-------------|
| `default` | Varies | Varies | Generic warning |
| `offensive` | High | No | Offensive search terms |
| `subjective` | Low | No | Recommendations vs. search |
| `selfharm` | Critical | Yes | Suicide/self-harm intent |
| `coversearch` | Low | No | Suggest using Cover API |

## Implementation in Rails

### Service Class

```ruby
# app/services/talpa_api_service.rb
service = TalpaApiService.new
results = service.search("Hampton Sides", page: 1, limit: 20)
```

### Controller Action

```ruby
# app/controllers/books_controller.rb
def search_talpa
  service = TalpaApiService.new
  result = service.search(params[:query], page: params[:page] || 1)
  render json: result
end
```

### JavaScript (Stimulus)

```javascript
// app/javascript/controllers/book_search_controller.js
async search(event) {
  const response = await fetch(this.searchUrlValue, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-CSRF-Token": this.csrfToken
    },
    body: JSON.stringify({ query: this.queryTarget.value })
  })
  const data = await response.json()
  this.displayResults(data)
}
```

## Rate Limits & Quotas

- **Daily Quota**: Set by LibraryThing (contact them for details)
- **Rate Limit**: Requests per second (enforced by LibraryThing)
- **Max Results**: 50 per page
- **Caching**: Enabled by default (speeds up repeated searches)

## Best Practices

1. **Respect Rate Limits**: Don't spam requests
2. **Use Caching**: Let LibraryThing cache identical searches
3. **Handle Warnings**: Check for `stop: true` warnings
4. **Error Messages**: Display user-friendly messages
5. **Token Security**: Never expose token in client-side code
6. **Pagination**: Use pagination for large result sets
7. **Natural Language**: Take advantage of NLP capabilities

## Testing

### Test Searches

- `"Hampton Sides"` - Author search
- `"astronaut stranded on mars"` - Natural language
- `"1980s teen movies"` - Movies (not just books)
- `"Ghost Soldiers"` - Specific title

### Test Error Handling

- Invalid token → Error code 2
- Many rapid requests → Error code 102
- After daily quota → Error code 101

## LibraryThing Work URLs

Results include `work_id`. View on LibraryThing:

```
https://www.librarything.com/work/{work_id}
```

Example:

```
https://www.librarything.com/work/216704
```

## Getting Help

- **API Keys**: <https://www.librarything.com/services/keys.php>
- **Support**: <talpa@librarything.com>
- **Library-Specific**: Contact LibraryThing for library collection integration
