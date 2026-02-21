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
* research weather forecast gems

### DESIGN QUESTIONS

### Data
Retrieve forecast data for the given address. This should include, at minimum, the current temperature (Bonus points - Retrieve high/low and/or extended forecast)

- which service to use?
- what does extended mean? 5-day, 10-day, and/or month?

### Cache
Cache the forecast details for 30 minutes for all subsequent requests by zip codes. Display indicator if result is pulled from cache.

- production would normally mean redis

### Page layout
- single resource or standard routes?
  - single is clean, simplicity
  - resource routes with zip codes as an id?
  - having a main index page could show previous searches, possibly reports ... might be nice but scope-creepy

### frontend
- tailwind or bootstrap?
- cdn or gem?
- simple rendering or turbo frames?
