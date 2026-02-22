# Weather Forecast

## Overview

A Rails app that accepts a US address, geocodes it, fetches a weather forecast
and caches the result for 30 minutes keyed by zip code. Subsequent lookups
within that window are served from cache with a visible indicator.

### Stack

* Ruby 3.4.3
* Rails 8.0.2
* SQLite3 2.6

## TODO

* add rspec and simplecov - *DONE*
* add rubocop, why not - *DONE*
* research weather forecast apis - *DONE*
* research geocoding apis - *DONE*
* add geocoder gem - *DONE*
* add AddressService to wrap geocoder search - *DONE*
* add weather_gov_api gem and rake task to test calls - *DONE*
* add WeatherService to wrap the weather_gov_api calls - *DONE*
* add Forecasts controller with an index - *DONE*
* add caching to Forecasts controller - *DONE*

### DESIGN QUESTIONS

### Data
Retrieve forecast data for the given address. This should include, at minimum, the current temperature (Bonus points - Retrieve high/low and/or extended forecast)

- Accept an address as input
  - assume US only? *YES*
  - parse out from text box?
  - allow city and state, or zip input fields?
      - validation rules?

- which service to use?
  - <https://github.com/JeffreyMPrice/weather_gov_api>
      - updated last year
      - data from weather.gov
      - 7 day forecast available
      - lat/long inputs only, would need additional geo lookup call 👎
  - <https://github.com/dblock/open-weather-ruby-client>
      - free tier: 60 calls/min, current + 5-day forecast - <https://home.openweathermap.org/myservices>
      - accepts city, zip code directly for US — no geocoding needed 👍 but address would need parsing 👎
  - <https://open-meteo.com>
      - completely free, no API key required 👍
      - Only for non-commercial use and less than 10.000 daily API calls.
      - lat/long only — would need geocoding call 👎
      - no gem, raw HTTP calls
      - forecasts for up to 16 days 👍
  - <https://www.weatherapi.com/pricing.aspx>
      - free includes 3-day forecast
      - zip, city, coordinates supported - <https://www.weatherapi.com/docs/> (see Request Param)

- what does extended mean? 5-day, 10-day, and/or month?

- Geocoding? if going with a lat/lon lookup service
  - <https://www.rubygeocoder.com>
      - getting a "Geocoding API's response was not valid JSON" response with a simple irb call 👎
      - ^ solution was to pre-configure http_headers
  - <https://openweathermap.org/api/geocoding-api>

### Cache
Cache the forecast details for 30 minutes for all subsequent requests by zip codes. Display indicator if result is pulled from cache.

- production would normally mean redis
- button to bust the cache?

### Page layout
- single resource or standard routes?
  - single is clean, simplicity
  - resource routes with zip codes as an id?
  - having a main index page could show previous searches, possibly reports ... might be nice but scope-creepy

### frontend
- tailwind or bootstrap?
- cdn or gem?
- simple rendering or turbo frames?
