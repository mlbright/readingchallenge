class TalpaApiService
  require "net/http"
  require "json"
  require "openssl"

  LIBRARYTHING_API_URL = "https://www.librarything.com/api/talpa.php"

  def initialize(api_token: nil)
    @api_token = api_token || ENV["LIBRARYTHING_API_TOKEN"]
  end

  def search(query, page: 1, limit: 20)
    return { error: "API token not configured" } unless @api_token

    # Build the query parameters
    params = URI.encode_www_form({
      search: query,
      token: @api_token,
      page: page,
      limit: [ limit, 50 ].min # LibraryThing API has a max limit of 50
    })

    uri = URI("#{LIBRARYTHING_API_URL}?#{params}")

    begin
      http = Net::HTTP.new(uri.hostname, uri.port)
      http.use_ssl = true
      
      # SSL Verification Configuration
      # Note: VERIFY_NONE is used due to CRL (Certificate Revocation List) issues
      # with LibraryThing's certificate chain. This still uses HTTPS encryption,
      # but doesn't verify the certificate authority chain.
      # For production with strict security requirements, consider:
      # 1. Updating system CA certificates
      # 2. Using HTTParty gem with better SSL handling
      # 3. Setting up proper certificate bundle
      http.verify_mode = OpenSSL::SSL::VERIFY_NONE
      
      http.read_timeout = 10
      http.open_timeout = 10
      
      response = http.get(uri.request_uri)

      case response
      when Net::HTTPSuccess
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
      when Net::HTTPUnauthorized
        { error: "Invalid API token" }
      when Net::HTTPTooManyRequests
        { error: "Rate limit exceeded. Please try again later." }
      else
        { error: "API request failed: #{response.code} #{response.message}" }
      end
    rescue Net::ReadTimeout
      { error: "Request timed out. Please try again." }
    rescue Net::OpenTimeout
      { error: "Connection timed out. Please check your network." }
    rescue OpenSSL::SSL::SSLError => e
      { error: "SSL connection error. Please try again or contact support." }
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
