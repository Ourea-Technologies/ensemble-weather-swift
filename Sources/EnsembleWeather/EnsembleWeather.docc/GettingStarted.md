# Getting started

Make a first forecast call, add an API key, and handle errors.

## Add the package

```swift
.package(url: "https://github.com/Ourea-Technologies/ensemble-weather-swift", from: "0.1.0")
```

and add `"EnsembleWeather"` to your target's dependencies.

## Call anonymously

Forecasts, current conditions and alerts for named locations work without a
key, at the Free tier:

```swift
let client = Client()
let forecast = try await client.forecast(for: "or/mt-hood-meadows")
for hour in forecast.series.timeseries ?? [] {
    print(hour.validTime, hour.ensemble.temperature.range(.p10ToP90) as Any)
}
```

## Add a key

Pass it to the client, or set `OUREA_API_KEY` in the environment. Create an
account at <https://oureawx.com/register>, then make a key at
<https://oureawx.com/account>. A free key gets 1,000 forecasts at any
coordinates per UTC calendar month, then `429 MONTHLY_QUOTA_EXCEEDED` until the
month turns. A Pro key makes those unmetered and adds current conditions and
alerts at coordinates, 15 days, per-model data and every member variable. See
<https://oureawx.com/pricing>.

```swift
let client = Client(apiKey: "ow_...")
let point = try await client.getPointForecast(latitude: 45.3311, longitude: -121.6649, elevationMeters: 1661)
```

Search, composition, catalog detail and attribution are sent without the key even when
the client has one, so the edge cache can share them between all callers.
Set ``Client/Configuration/sendsKeyOnOpenRoutes`` to change that.

## Handle errors

Every call throws ``OureaError``. Switch on its
``OureaError/category``, or compare its ``OureaError/code``:

```swift
do {
    _ = try await client.getPointForecast(latitude: 51.5, longitude: -0.1)
} catch let error as OureaError where error.code == .outsideCoverage {
    print(error.message)
}
```

Connection errors, 429, 502, 503 and 504 are retried (twice by default) with
`Retry-After` or full-jitter backoff. Read the rate-limit state from
``ResponseMetadata/rateLimit`` or ``Client/rateLimit``.

## Caching

The client keeps an in-memory `ETag` cache (256 entries, 32 MiB) and
revalidates with `If-None-Match`; a `304` returns the cached body with
``ResponseMetadata/cacheStatus`` set to
``ResponseMetadata/CacheStatus/revalidated``. Pass your own
``ResponseCache``, or `nil` to turn caching off.
