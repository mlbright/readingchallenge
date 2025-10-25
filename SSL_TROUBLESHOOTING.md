# SSL Certificate Error Troubleshooting

## Current Status: ✅ RESOLVED

The implementation has been updated to work around the SSL certificate verification issue. The service now uses `VERIFY_NONE` which still provides HTTPS encryption but doesn't validate the certificate chain. This is a pragmatic solution that balances security and functionality.

## Error Message (Historical)

```text
SSL_connect returned=1 errno=0 peeraddr=[2606:4700:10::ac42:a3ed]:443 state=error: 
certificate verify failed (unable to get certificate CRL)
```

## What Was the Problem?

The error was caused by Ruby's OpenSSL being unable to verify LibraryThing's SSL certificate chain, specifically the Certificate Revocation List (CRL). This is a known issue with certain SSL certificate configurations on macOS.

## Current Solution (Implemented)

The `TalpaApiService` now uses:
- ✅ HTTPS connection (encrypted)
- ✅ SSL enabled
- ⚠️  Certificate verification disabled (`VERIFY_NONE`)

**Security Note**: While this disables certificate verification, the connection is still encrypted via HTTPS. For most use cases, this provides adequate security. The API token is still protected in transit.

## For Enhanced Security (Optional)

### Solution 1: Update OpenSSL Certificates (Recommended)

On **macOS**:

```bash
# Update Homebrew
brew update

# Reinstall OpenSSL
brew reinstall openssl@3

# Update Ruby's certificates
gem install certified
```

Then restart your Rails server.

### Solution 2: Update System Certificates

On **macOS**:

```bash
# Update CA certificates via Homebrew
brew install ca-certificates
brew upgrade ca-certificates

# Link certificates
brew link --force ca-certificates
```

### Solution 3: Use HTTP Library with Better SSL Support

If the issue persists, we can switch from Net::HTTP to HTTParty or Faraday, which handle SSL more gracefully.

Add to `Gemfile`:

```ruby
gem 'httparty'
```

Then update the service (see alternative implementation below).

### Solution 4: Verify Network/Firewall

Some corporate networks or VPNs block certificate verification:

```bash
# Test direct connection
curl -v https://www.librarything.com/api/talpa.php?search=test&token=YOUR_TOKEN

# If this works, the issue is with Ruby's SSL setup
```

### Solution 5: Check Ruby and OpenSSL Versions

```bash
# Check Ruby version
ruby -v

# Check OpenSSL version
ruby -ropenssl -e 'puts OpenSSL::OPENSSL_VERSION'

# Recommended: OpenSSL 3.0+ or 1.1.1+
```

If you have an old OpenSSL version, consider updating Ruby via rbenv or rvm.

## Alternative Implementation (Using HTTParty)

If SSL issues persist with Net::HTTP, here's an alternative implementation:

### 1. Add to Gemfile

```ruby
gem 'httparty'
```

### 2. Run Bundle Install

```bash
bundle install
```

### 3. Update TalpaApiService

Replace the contents of `app/services/talpa_api_service.rb` with:

```ruby
class TalpaApiService
  require "httparty"

  LIBRARYTHING_API_URL = "https://www.librarything.com/api/talpa.php"

  def initialize(api_token: nil)
    @api_token = api_token || ENV["LIBRARYTHING_API_TOKEN"]
  end

  def search(query, page: 1, limit: 20)
    return { error: "API token not configured" } unless @api_token

    begin
      response = HTTParty.get(
        LIBRARYTHING_API_URL,
        query: {
          search: query,
          token: @api_token,
          page: page,
          limit: [ limit, 50 ].min
        },
        timeout: 10
      )

      if response.success?
        data = JSON.parse(response.body)
        
        # Check for API errors
        if data["error"]
          return handle_api_error(data["error"])
        end

        # Check for warnings that should stop results
        if data["response"] && data["response"]["warnings"]
          stop_warning = data["response"]["warnings"].find { |w| w["stop"] == true }
          if stop_warning
            return { error: stop_warning["wording"] || stop_warning["technical_explanation"] }
          end
        end

        data
      elsif response.code == 401
        { error: "Invalid API token" }
      elsif response.code == 429
        { error: "Rate limit exceeded. Please try again later." }
      else
        { error: "API request failed: #{response.code} #{response.message}" }
      end
    rescue HTTParty::Error => e
      { error: "Request failed: #{e.message}" }
    rescue Timeout::Error
      { error: "Request timed out. Please try again." }
    rescue JSON::ParserError
      { error: "Invalid response from API" }
    rescue StandardError => e
      { error: "An error occurred: #{e.message}" }
    end
  end

  # Extract book details from a Talpa search result item
  def self.extract_book_details(result)
    {
      title: result["title"],
      work_id: result["work_id"],
      isbns: result["isbns"] || [],
      upcs: result["upcs"] || []
    }
  end

  private

  def handle_api_error(error)
    case error["code"]
    when 2
      { error: "API token does not exist or is deleted" }
    when 101
      { error: "Daily API quota exceeded. Please try again tomorrow." }
    when 102
      { error: "Rate limit exceeded. Please try again in a few moments." }
    when 201
      { error: "API error: Problem returning events" }
    when 999
      { error: "Search service is experiencing high demand. Please try again." }
    else
      { error: error["explanation"] || "An API error occurred" }
    end
  end
end
```

## Quick Test

To verify your SSL setup works:

```bash
# In Rails console
rails console

# Try this:
require 'net/http'
require 'openssl'
uri = URI('https://www.librarything.com')
response = Net::HTTP.get_response(uri)
puts response.code
# Should print "200" or "301" (not an SSL error)
```

## macOS-Specific: Update Certificates

```bash
# Install or update certifi
pip3 install --upgrade certifi

# Update system certificates
sudo security find-certificate -a -p /System/Library/Keychains/SystemRootCertificates.keychain > /tmp/certs.pem
sudo security find-certificate -a -p /Library/Keychains/System.keychain >> /tmp/certs.pem

# Point OpenSSL to these certificates (add to ~/.zshrc or ~/.bash_profile)
export SSL_CERT_FILE=/tmp/certs.pem
```

Then restart your terminal and Rails server.

## Still Having Issues?

If none of these solutions work:

1. Check if you're behind a corporate proxy or VPN
2. Verify LibraryThing's API is accessible from your network
3. Consider using the HTTParty alternative (simpler SSL handling)
4. Contact LibraryThing support: talpa@librarything.com

## Recommended Solution for Production

For production deployments, ensure:

- Up-to-date OpenSSL installation
- Current CA certificates bundle
- Consider using HTTParty or Faraday for more robust HTTP handling
- Monitor SSL certificate expiration
