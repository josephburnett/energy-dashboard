# Seed data for Energy Dashboard
# Creates a realistic campus scenario with 10 buildings, meters, and 3 years of readings
# moving toward net zero

puts "Seeding database..."

# Clear existing data
Reading.destroy_all
Meter.destroy_all
Consumer.destroy_all
Account.destroy_all
User.destroy_all

# Create admin user
admin = User.create!(
  username: "admin",
  password: "password"
)
puts "Created admin user (username: admin, password: password)"

# Create account
account = Account.create!(name: "Green Campus Initiative")
puts "Created account: #{account.name}"

# Building definitions
buildings = [
  { name: "Main Admin Building", square_feet: 45000, occupants: 120, operating_hours: 2400, base_consumption: 8000 },
  { name: "Science Center", square_feet: 65000, occupants: 200, operating_hours: 2600, base_consumption: 15000 },
  { name: "Library", square_feet: 35000, occupants: 80, operating_hours: 3200, base_consumption: 6000 },
  { name: "Student Union", square_feet: 28000, occupants: 150, operating_hours: 3000, base_consumption: 7000 },
  { name: "Engineering Hall", square_feet: 55000, occupants: 180, operating_hours: 2400, base_consumption: 12000 },
  { name: "Arts Complex", square_feet: 40000, occupants: 100, operating_hours: 2200, base_consumption: 5000 },
  { name: "Dormitory A", square_feet: 50000, occupants: 300, operating_hours: 8760, base_consumption: 9000 },
  { name: "Dormitory B", square_feet: 50000, occupants: 280, operating_hours: 8760, base_consumption: 8500 },
  { name: "Sports Center", square_feet: 75000, occupants: 50, operating_hours: 2000, base_consumption: 10000 },
  { name: "Data Center", square_feet: 15000, occupants: 10, operating_hours: 8760, base_consumption: 25000 }
]

# Seasonal consumption multipliers (monthly)
seasonal_factors = {
  1 => 1.3,   # January - high heating
  2 => 1.25,  # February
  3 => 1.1,   # March
  4 => 0.9,   # April
  5 => 0.85,  # May
  6 => 1.1,   # June - cooling starts
  7 => 1.35,  # July - peak cooling
  8 => 1.3,   # August
  9 => 1.0,   # September
  10 => 0.9,  # October
  11 => 1.1,  # November
  12 => 1.25  # December
}

# Solar production seasonal factors (monthly)
solar_factors = {
  1 => 0.4,   # January - low sun
  2 => 0.5,
  3 => 0.7,
  4 => 0.85,
  5 => 1.0,
  6 => 1.15,  # June - peak sun
  7 => 1.2,   # July
  8 => 1.1,
  9 => 0.9,
  10 => 0.7,
  11 => 0.5,
  12 => 0.35  # December - low sun
}

# Create consumers and meters
consumers = {}
consumption_meters = {}
production_meters = {}

buildings.each do |building_data|
  consumer = Consumer.create!(
    name: building_data[:name],
    properties: {
      "square_feet" => building_data[:square_feet],
      "occupants" => building_data[:occupants],
      "operating_hours" => building_data[:operating_hours]
    }
  )
  consumers[building_data[:name]] = consumer

  # Create consumption meter for each building
  meter = Meter.create!(
    name: "#{building_data[:name]} - Main Meter",
    meter_type: :consumption,
    canonical: true,
    account: account,
    consumer: consumer
  )
  consumption_meters[building_data[:name]] = { meter: meter, base: building_data[:base_consumption] }

  puts "Created consumer: #{consumer.name} with consumption meter"
end

# Science Center gets a second meter (lab wing)
lab_meter = Meter.create!(
  name: "Science Center - Lab Wing",
  meter_type: :consumption,
  canonical: true,
  account: account,
  consumer: consumers["Science Center"]
)
consumption_meters["Science Center Lab Wing"] = { meter: lab_meter, base: 5000 }
puts "Created Science Center Lab Wing meter"

# Solar production meters (sized to approach net zero over 3 years)
solar_arrays = [
  { building: "Science Center", name: "Science Center Solar Array", capacity: 700, online_date: Date.new(2022, 1, 1) },
  { building: "Sports Center", name: "Sports Center Solar Array", capacity: 200, online_date: Date.new(2023, 6, 1) },
  { building: "Main Admin Building", name: "Admin Building Solar Array", capacity: 100, online_date: Date.new(2024, 3, 1) }
]

solar_arrays.each do |solar|
  meter = Meter.create!(
    name: solar[:name],
    meter_type: :production,
    canonical: true,
    account: account,
    consumer: consumers[solar[:building]]
  )
  production_meters[solar[:name]] = { meter: meter, capacity: solar[:capacity], online_date: solar[:online_date] }
  puts "Created production meter: #{solar[:name]}"
end

# Bank meter for net metering credits
bank_meter = Meter.create!(
  name: "Net Metering Bank",
  meter_type: :bank,
  canonical: true,
  account: account,
  consumer: nil
)
puts "Created bank meter"

# Generate 3 years of monthly readings (Jan 2022 - Dec 2024)
start_date = Date.new(2022, 1, 1)
end_date = Date.new(2024, 12, 31)

current_date = start_date
reading_count = 0

while current_date <= end_date
  year = current_date.year
  month = current_date.month

  # Year-over-year efficiency improvement factor (5% per year)
  efficiency_factor = case year
  when 2022 then 1.0
  when 2023 then 0.95
  when 2024 then 0.90
  end

  # Dorm summer reduction (June-August)
  dorm_factor = (month >= 6 && month <= 8) ? 0.4 : 1.0

  # Create consumption readings
  consumption_meters.each do |name, data|
    meter = data[:meter]
    base = data[:base]

    # Apply seasonal and efficiency factors
    seasonal = seasonal_factors[month]

    # Special handling for dorms
    if name.include?("Dormitory")
      value = -(base * seasonal * efficiency_factor * dorm_factor)
    # Data center is constant (no seasonal variation)
    elsif name.include?("Data Center")
      value = -(base * efficiency_factor)
    else
      value = -(base * seasonal * efficiency_factor)
    end

    # Add some randomness (+/- 10%)
    value = value * (0.9 + rand * 0.2)

    Reading.create!(
      meter: meter,
      timestamp: current_date.to_time + 12.hours,
      value_rel: value.round(2),
      who: "System Import",
      confidence: 1.0
    )
    reading_count += 1
  end

  # Create production readings for online solar arrays
  production_meters.each do |name, data|
    meter = data[:meter]
    capacity = data[:capacity]
    online_date = data[:online_date]

    next if current_date < online_date

    # Solar output based on capacity (kWh per month for given capacity in kW)
    # Rough estimate: capacity * hours of sun per month * efficiency
    base_output = capacity * 150  # ~150 equivalent full sun hours per month
    solar_seasonal = solar_factors[month]

    # Production increases slightly year over year as panels optimize
    production_factor = case year
    when 2022 then 0.95
    when 2023 then 1.0
    when 2024 then 1.02
    end

    value = base_output * solar_seasonal * production_factor
    # Add some randomness (+/- 15% for weather variation)
    value = value * (0.85 + rand * 0.3)

    Reading.create!(
      meter: meter,
      timestamp: current_date.to_time + 12.hours,
      value_rel: value.round(2),
      who: "System Import",
      confidence: 1.0
    )
    reading_count += 1
  end

  current_date = current_date.next_month
end

puts "Created #{reading_count} readings"

# Calculate and report net zero trajectory
puts "\n=== Net Zero Trajectory ==="
[ 2022, 2023, 2024 ].each do |year|
  year_start = Date.new(year, 1, 1)
  year_end = Date.new(year, 12, 31)

  consumption = Reading.joins(:meter)
    .where(meters: { meter_type: :consumption, canonical: true })
    .where(timestamp: year_start..year_end)
    .sum(:value_rel)

  production = Reading.joins(:meter)
    .where(meters: { meter_type: :production, canonical: true })
    .where(timestamp: year_start..year_end)
    .sum(:value_rel)

  net = consumption + production
  ratio = production / consumption.abs * 100

  puts "#{year}: Consumption: #{consumption.round(0)} kWh, Production: #{production.round(0)} kWh, Net: #{net.round(0)} kWh (#{ratio.round(1)}% offset)"
end

puts "\n=== Seed Complete ==="
puts "Login with: admin / password"
