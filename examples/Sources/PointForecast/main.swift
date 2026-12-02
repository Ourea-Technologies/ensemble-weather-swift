// SPDX-License-Identifier: BSD-2-Clause
// Point forecast: a forecast at coordinates and a given elevation (Timberline
// Lodge's upper mountain), with a free API key. A free API key gets 1,000
// coordinate forecasts a month. Make one at https://oureawx.com/account and
// export it as OUREA_API_KEY; without one this example says so and exits 0.

import EnsembleWeather
import Foundation

// free API key, 1,000 coordinate forecasts a month
guard let apiKey = ProcessInfo.processInfo.environment["OUREA_API_KEY"], !apiKey.isEmpty else {
    print("PointForecast: set OUREA_API_KEY to your free API key to run this example.")
    exit(0)
}

let client = Client(apiKey: apiKey)
let forecast = try await client.getPointForecast(
    latitude: 45.3311, longitude: -121.7113, elevationMeters: 1829,
    options: ForecastOptions(maxHours: 48))

if let point = forecast.point {
    print(
        "Grid point \(point.latitude), \(point.longitude) at \(point.elevation) \(forecast.units.heightUnit)"
    )
}
for hour in (forecast.series.timeseries ?? []).prefix(6) {
    let wind = hour.ensemble.windSpeed
    print(
        "\(hour.validTime): \(hour.conditionText); wind median \(wind.median.map { "\($0)" } ?? "n/a") \(forecast.units.speedUnit)"
    )
}
