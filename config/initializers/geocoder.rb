# http_headers fix the error "Geocoding API's response was not valid JSON"
Geocoder.configure(
  timeout: 10,
  http_headers: { 'User-Agent' => 'iWeatherForecast/1.0' }
)
