// SPDX-License-Identifier: BSD-2-Clause
// Error handling: a Pro-only option refused with PRO_REQUIRED, a free key's
// monthly coordinate allowance used up (MONTHLY_QUOTA_EXCEEDED), an
// out-of-coverage error caught by its code, and the rate-limit state. Runs
// with or without OUREA_API_KEY (a free API key, 1,000 coordinate forecasts a
// month).

import EnsembleWeather

let client = Client()  // reads OUREA_API_KEY, if set

// A Pro-only option: per-model breakdowns. A free key or no key gets
// 403 PRO_REQUIRED; a Pro key gets the forecast.
var withModels = ForecastOptions()
withModels.includesModels = true
do {
    _ = try await client.forecast(for: "or/mt-hood-meadows", options: withModels)
    print("models: served (a Pro key)")
} catch let error as OureaError where error.category == .permission {
    print("needs Pro: \(error.code?.rawValue ?? ""): \(error.message)")
}

// A forecast by coordinates. A free key has 1,000 a month; past that the API
// answers 429 MONTHLY_QUOTA_EXCEEDED until 00:00 UTC on the 1st, and
// retryAfter is the seconds until then. With no key it is PRO_REQUIRED, and
// may name a nearby location that needs no key.
let monthlyQuotaExceeded = ErrorCode(rawValue: "MONTHLY_QUOTA_EXCEEDED")
do {
    _ = try await client.getPointForecast(latitude: 45.33, longitude: -121.67)
    print("coordinates: served")
} catch let error as OureaError where error.code == monthlyQuotaExceeded {
    print("monthly coordinate allowance used up; resets in \(Int(error.retryAfter ?? 0)) s")
} catch let error as OureaError where error.category == .rateLimited {
    print("rate limited; retry after \(Int(error.retryAfter ?? 0)) s")
} catch let error as OureaError where error.category == .permission {
    if let near = error.nearestLocation {
        print("no key: try \(near.url) (\(near.slug), \(near.distanceKilometers) km away)")
    } else {
        print("no key: \(error.code?.rawValue ?? ""): \(error.message)")
    }
}

// Coordinates outside the forecast domain (CONUS).
do {
    _ = try await client.getPointForecast(latitude: 51.5, longitude: -0.1)  // London
} catch let error as OureaError where error.code == .outsideCoverage {
    print("Outside the forecast domain (\(error.code?.rawValue ?? "")): \(error.message)")
} catch let error as OureaError where error.category == .permission {
    print("no key: \(error.code?.rawValue ?? "")")  // no key: PRO_REQUIRED comes first
}

let forecast = try await client.forecast(for: "or/mt-hood-meadows")
if let rateLimit = forecast.metadata.rateLimit {
    print(
        "Rate limit: \(rateLimit.remaining ?? 0) of \(rateLimit.limit ?? 0) left, resets in \(rateLimit.resetSeconds ?? 0) s"
    )
} else {
    print("This response carries no rate-limit headers (an edge-cacheable anonymous response).")
}
