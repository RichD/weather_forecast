# Weather Forecast

## Overview

A Rails app that accepts a US address, geocodes it, fetches a weather forecast
and caches the result for 30 minutes keyed by zip code. Subsequent lookups
within that window are served from cache with a visible indicator.

### Stack

* Ruby 3.4.3
* Rails 8.0.2
* SQLite3 2.6

## Object Decomposition

### AddressService
Stateless service class wrapping the `geocoder` gem.

Called via `AddressService.call(address)`.

Accepts a US address string in any common format (city, city/state, zip, full address)
and returns a status hash. Non-US addresses and geocoding failures return an error hash.

```ruby
# success
{
  status: :success,
  latitude: 33.8139,
  longitude: -118.3534,
  state: "California",
  zip_code: "90505"
}
# NOTE: zip_code is nil for city-only lookups where multiple zip codes exist, i.e. "Chicago"

# error — blank or unresolvable address
{ status: :error, message: "invalid address" }

# error — non-US address
{ status: :error, message: "United Kingdom forecasts are not supported" }

# error — geocoding service failure
{ status: :error, message: "geocoding service unavailable" }
```

### WeatherService
Instance-based service wrapping the `weather_gov_api` gem. 

Called via
`WeatherService.new.current(...)` and `WeatherService.new.forecast(...)`.

Accepts decimal coordinates and returns a status hash. 

```ruby
# current — success
{ status: :success, temperature: 68.0 }

# forecast — success
{
  status: :success,
  results: {
    "2026-02-22" => [52],
    "2026-02-23" => [75, 54]
  }
}

# error (both methods)
{ status: :error, message: "weather service unavailable" }
```

### ForecastsController
Aggregates data from `AddressService` and `WeatherService` via `before_actions`.

Owns 30-minute cache keyed by zip code. City-only lookups bypass the cache. 

Sets `@cached_current`
and `@cached_forecast` for the cache indicator in the view.

## Scalability

**Cache store** — `MemoryStore` is per-process and doesn't survive restarts. Production
would use Redis, which is shared across processes and persists across deploys.

**Cache key design** — keying by zip code means many users in the same area share one
cached result. This is intentional — a busy zip code benefits the most from caching.

**Cache pre-warming** — a background job could pre-warm cache for high-traffic zip codes
based on lookup frequency or population density, so those requests never hit the API cold.

**City-only lookups** — addresses without a resolvable zip code (e.g. "Chicago") bypass
the cache entirely. A future iteration could attempt to parse a zip code from the address
string via regex before the geocoder call, increasing cache hit rate. Popular cities
could also be assigned a canonical zip code for caching purposes.

**Service objects** — `AddressService` is stateless and `WeatherService` is cheaply
instantiated, both safe under concurrent load with no shared mutable state.

**External API limits** — weather.gov has no documented rate limit but Nominatim (the
default Geocoder backend) does. At scale, a dedicated geocoding provider such as Google
Maps or Mapbox would be more appropriate.

## TODO

* add rspec and simplecov - *DONE*
* add rubocop, why not - *DONE*
* research weather forecast apis - *DONE*
* research geocoding apis - *DONE*
* add `geocoder` gem - *DONE*
* add AddressService to wrap `geocoder` search - *DONE*
* add `weather_gov_api` gem and rake task to test calls - *DONE*
* add WeatherService to wrap the `weather_gov_api` calls - *DONE*
* add Forecasts controller with an index - *DONE*
* add caching to Forecasts controller - *DONE*

### Design Decisions

**US only** — address input is free-form text, geocoded via the `geocoder` gem using
Nominatim. Non-US addresses are rejected. Zip-only input appends ", USA" to avoid
ambiguous geocoder results.

**Weather API** — chose [weather_gov_api](https://github.com/JeffreyMPrice/weather_gov_api)
over open-meteo and openweathermap. Free, no API key, 7-day forecast, and has a Ruby gem.
Requires lat/long so geocoding is a necessary first step.

**Cache** — `MemoryStore` in development, Redis in production. Keyed by zip code,
30-minute expiry. City-only lookups bypass the cache. Cache hit indicator shown in UI.

**Page layout** — single `GET /` action, form and results on the same page. No persistent
resource, no database. Simple and focused.

**Frontend** — Bootstrap via CDN, no gem or asset pipeline involvement.
