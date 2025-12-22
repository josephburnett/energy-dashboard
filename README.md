# Energy Dashboard

A Rails application for tracking energy consumption and production across buildings, with the goal of achieving net zero.

## Features

- **Net Zero Dashboard** - Track consumption vs production over time with interactive charts
- **Usage Intensity** - Rank buildings by energy efficiency (kWh per sq ft or per occupant)
- **Multi-meter Support** - Buildings can have multiple consumption and production meters
- **Solar Tracking** - Monitor solar array production alongside consumption

## Setup

```bash
bundle install
rails db:setup    # Creates database, runs migrations, and seeds example data
```

## Running

```bash
bin/dev           # Starts Rails server with Tailwind CSS watcher
```

Visit `http://localhost:3000` and log in with:
- **Username:** admin
- **Password:** password

## Example Data

The seed data includes a campus scenario with:
- 10 buildings with varying sizes and operating hours
- 3 solar arrays that come online progressively
- 3 years of monthly readings (2022-2024)
- Trajectory from 66% to 113% net zero offset

## Testing

```bash
bundle exec rspec
```

## Data Model

| Model | Purpose |
|-------|---------|
| Account | Groups meters together |
| Consumer | A building or facility with properties (sq ft, occupants) |
| Meter | Tracks consumption, production, or bank credits |
| Reading | Energy values with sign convention (negative=consumption, positive=production) |
