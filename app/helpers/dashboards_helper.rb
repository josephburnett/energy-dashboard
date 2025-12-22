module DashboardsHelper
  def intensity_color_class(intensity, all_data)
    return "text-gray-600" if all_data.empty?

    max_intensity = all_data.map { |d| d[:intensity] }.max
    min_intensity = all_data.map { |d| d[:intensity] }.min
    range = max_intensity - min_intensity

    return "text-gray-600" if range.zero?

    normalized = (intensity - min_intensity) / range

    case normalized
    when 0.0..0.33 then "text-green-600"
    when 0.33..0.66 then "text-yellow-600"
    else "text-red-600"
    end
  end
end
