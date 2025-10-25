class TalpaApiService
  require "net/http"
  require "json"

  TALPA_API_URL = "https://api.talpa.dev/v1/search"

  def initialize(api_key: nil)
    @api_key = api_key || ENV["TALPA_API_KEY"]
  end

  def search(query, page: 1, limit: 20)
    return { error: "API key not configured" } unless @api_key

    uri = URI(TALPA_API_URL)
    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["X-API-Key"] = @api_key
    request.body = {
      query: query,
      page: page,
      limit: limit
    }.to_json

    begin
      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, read_timeout: 10) do |http|
        http.request(request)
      end

      case response
      when Net::HTTPSuccess
        JSON.parse(response.body)
      when Net::HTTPUnauthorized
        { error: "Invalid API key" }
      when Net::HTTPTooManyRequests
        { error: "Rate limit exceeded. Please try again later." }
      else
        { error: "API request failed: #{response.code} #{response.message}" }
      end
    rescue Net::ReadTimeout
      { error: "Request timed out. Please try again." }
    rescue StandardError => e
      { error: "An error occurred: #{e.message}" }
    end
  end

  # Extract book details from a Talpa search result item
  def self.extract_book_details(result)
    {
      title: result["title"],
      work_id: result["work_id"],
      isbns: result["isbns"] || []
    }
  end
end
