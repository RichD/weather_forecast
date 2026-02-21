namespace :address do
  #### test cases ####
  # bin/rails "address:info['Redondo Beach, CA']" ### zip code included
  # bin/rails "address:info[Chicago]" ### zip code missing because it has multiple
  # bin/rails "address:info[90505]" ### zip code only
  # bin/rails "address:info[]" ### invalid address
  # bin/rails "address:info[London]" ### non-US address
  desc 'Get address latitude, longitude, state, and zip_code'
  task :info, [:address] do |_, args|
    # http_headers fix the error "Geocoding API's response was not valid JSON"
    Geocoder.configure(
      timeout: 10,
      http_headers: { 'User-Agent' => 'iWeatherForecast/1.0' }
    )

    # otherwise geocoder returns Estonia for 90505
    args[:address] << ', USA' if args[:address].match?(/^\d{5}$/)

    search = Geocoder.search(args[:address])

    # geocoder doesn't throw exceptions on bad input
    if search.empty?
      puts 'invalid address'
      exit
    end

    country = search.first.country

    unless country == 'United States'
      puts "#{country} forecasts are not supported"
      exit
    end

    # round to 4 to prevent this error:
    # Adjusting Precision Of Point Coordinate (WeatherGovApi::ApiError)
    latitude, longitude = search.first.coordinates.map { |c| c.round(4) }

    # geocoder won't return postal_code of you pass in a city that has multiple
    zip_code = search.first.postal_code
    state = search.first.state

    puts "latitude  : #{latitude}"
    puts "longitude : #{longitude}"
    puts "state     : #{state}"
    puts "zip_code  : #{zip_code}"
  end
end
