# Energy Dashboard Project

## Overview

The purpose of this system is to optimize and track energy usage, with the objective of achieving net zero. The system tracks energy flow in kilowatt hours (kw/h), not financial accounting.

## Entity Model

### Account

An Account is the fundamental containing unit for Meters. Accounts have a contractual agreement for the price of power.

Properties:

- `id` (system generated, numeric)
- `name` (user generated, string)
- `base_charge_dollars` (numeric)

### Terms

The Terms of an Account define the rates charged over a given time period.

Properties:

- `id` (system generated, numeric)
- `account_id` (reference to Account id)
- `usage_dollars_per_unit` (numeric)
- `usage_multiplier` (numeric)
- `demand_charge_dollars` (numeric)
- `begin` (inclusive, date, nullable)
- `end` (exclusive, date, nullable)

Temporal rules:

- It is invalid for more than one Terms to be active at any given moment.
- It is invalid for there to be no active Terms for any given moment.
- The active Terms is determined by: `begin <= now` (or `begin` is null) AND `end > now` (or `end` is null).
- When first created, the Terms for an Account will have `begin` and `end` as null, meaning “always active until changed.”
- When rates change, set the current Terms’ `end` to the changeover date and create a new Terms with `begin` equal to that date. Future Terms can be scheduled by setting `begin` to a future date.

### Meter

A Meter represents a unit which provides readings of either production or consumption of energy. The Meter’s units are always kilowatt hours (kw/h).

Properties:

- `id` (system generated, numeric)
- `name` (user generated, string)
- `type` (“consumption”, “production”, or “bank”)
- `canonical` (boolean)
- `account_id` (reference to Account id, required)
- `consumer_id` (reference to Consumer id, nullable)

Type definitions:

- **Consumption**: A meter measuring energy drawn from the grid (e.g., the meter on the side of a building).
- **Production**: A meter measuring energy generated (e.g., solar panels, generators).
- **Bank**: A meter representing a “bank” of credited kw/h, typically at the account level rather than tied to a physical location.

A **canonical** Meter is part of a financial contract or otherwise “official.” Non-canonical meters may be used for internal attribution but are excluded from external reporting.

### Reading

Readings are individual data points taken from a Meter.

Properties:

- `id` (system generated, numeric)
- `meter_id` (reference to Meter id)
- `timestamp` (datetime, required)
- `value_abs` (numeric, nullable)
- `value_rel` (numeric, nullable)
- `who` (individual providing reading, string)
- `confidence` (how accurate this reading is, from 0.0 to 1.0, default 1.0)

`value_abs` and `value_rel` are mutually exclusive; exactly one must be provided.

#### Sign Convention

The sign of a reading value represents its effect on the system:

- **Negative** = consumption (energy used)
- **Positive** = production (energy added)

For `value_rel`, the sign is intrinsic to the value. Summing all `value_rel` values across canonical readings yields the net energy position directly.

For `value_abs`, the raw value is just what’s on the dial. To determine the effect on the system:

1. Calculate the delta from the previous reading for that meter.
1. Apply the sign based on the Meter’s type:
- Consumption meters: positive delta on the dial = negative effect (energy consumed)
- Production meters: positive delta on the dial = positive effect (energy produced)
- Bank meters: sign follows the delta directly (decrease = consumption, increase = production)

The relative value is the meaningful impact and is what the system uses for analysis.

### Consumer

A Consumer is a building or similar entity which consumes power. Consumers have additional properties that enable calculating energy usage “intensity.”

Properties:

- `id` (system generated, numeric)
- `name` (user generated, string)
- `properties` (map string → string)

Example properties: `square_feet`, `occupants`, `operating_hours`.

## Relationships

- An Account has many Meters
- A Meter belongs to exactly one Account
- A Meter belongs to zero or one Consumer
- A Consumer has zero or more Meters
- A Meter has many Readings
- A Reading belongs to exactly one Meter
- An Account has many Terms
- A Terms belongs to exactly one Account
- There is exactly one Terms active for an Account at any given moment, as determined by the `begin` and `end` dates

## Views

### Net Zero

The Net Zero view is a graph of consumption versus production over time for all Accounts.

Calculation:

- Sum all `value_rel` from canonical Readings (or derived relative values from `value_abs` readings)
- Because the sign convention is intrinsic, the sum directly yields the net position
- Positive net = producing more than consuming
- Negative net = consuming more than producing
- Zero = net zero achieved

Display:

- Stacked visualization showing consumption (negative), production (positive), and bank contributions
- Running total showing net position over time

Filters:

- By Account
- By Consumer
- By date range

### Usage Intensity

The Usage Intensity view is a ranked list of Consumers by the intensity of their energy usage relative to a given property.

Calculation:

- For each Consumer, sum the energy consumption from associated canonical Readings
- Divide by the value of the selected property (e.g., `square_feet`)
- Rank from highest to lowest intensity

This reveals which Consumers are using the most energy per unit of the chosen property, helping identify optimization opportunities.

## Out of Scope (for now)

- **Bill reconciliation**: The system does not track actual utility bills or reconcile calculated costs against billed amounts.
- **Demand charge calculation**: Demand charges are determined by the utility based on peak usage intervals. The system does not capture the granular interval data needed to calculate this independently.