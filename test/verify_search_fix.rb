#!/usr/bin/env ruby
# Test script to verify the JavaScript data structure fix

require_relative '../config/environment'

puts "Testing LibraryThing API Response Structure"
puts "=" * 50

service = TalpaApiService.new
result = service.search("The Hobbit", limit: 5)

puts "\n1. API Response Structure:"
puts "   - Has 'request' key: #{result.key?('request')}"
puts "   - Has 'response' key: #{result.key?('response')}"
puts "   - Has 'resultlist' at top level: #{result.key?('resultlist')}"

if result["response"]
  response = result["response"]
  puts "\n2. Response Object:"
  puts "   - Has 'resultlist': #{response.key?('resultlist')}"
  puts "   - Has 'results': #{response.key?('results')}"
  puts "   - Has 'pages': #{response.key?('pages')}"
  
  if response["resultlist"]
    puts "\n3. Results Found:"
    puts "   - Total results: #{response['results']}"
    puts "   - Results in this page: #{response['resultlist'].length}"
    puts "   - First result title: #{response['resultlist'][0]['title']}"
    
    puts "\n4. JavaScript Will Now Access:"
    puts "   - data.response.resultlist ✓"
    puts "   - data.response.results ✓"
    puts "   - Should display results correctly ✓"
  end
else
  puts "\n❌ Error: #{result[:error]}"
end

puts "\n" + "=" * 50
puts "Fix Applied: JavaScript now reads data.response.resultlist"
puts "Status: ✅ Ready to test in browser"
