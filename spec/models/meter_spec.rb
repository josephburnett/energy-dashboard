require "rails_helper"

RSpec.describe Meter, type: :model do
  describe "validations" do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:meter_type) }
  end

  describe "associations" do
    it { should belong_to(:account) }
    it { should belong_to(:consumer).optional }
    it { should have_many(:readings).dependent(:destroy) }
  end

  describe "enum" do
    it { should define_enum_for(:meter_type).with_values(consumption: 0, production: 1, bank: 2) }
  end

  describe "scopes" do
    let!(:canonical_meter) { create(:meter, canonical: true) }
    let!(:non_canonical_meter) { create(:meter, canonical: false) }
    let!(:consumption_meter) { create(:meter, meter_type: :consumption) }
    let!(:production_meter) { create(:meter, meter_type: :production) }
    let!(:bank_meter) { create(:meter, meter_type: :bank) }

    it "returns canonical meters" do
      expect(Meter.canonical).to include(canonical_meter)
      expect(Meter.canonical).not_to include(non_canonical_meter)
    end

    it "returns consumption meters" do
      expect(Meter.consumption_meters).to include(consumption_meter)
      expect(Meter.consumption_meters).not_to include(production_meter)
    end

    it "returns production meters" do
      expect(Meter.production_meters).to include(production_meter)
      expect(Meter.production_meters).not_to include(consumption_meter)
    end

    it "returns bank meters" do
      expect(Meter.bank_meters).to include(bank_meter)
      expect(Meter.bank_meters).not_to include(consumption_meter)
    end
  end

  describe "#sign_multiplier" do
    it "returns -1 for consumption meters" do
      meter = build(:meter, meter_type: :consumption)
      expect(meter.sign_multiplier).to eq(-1)
    end

    it "returns 1 for production meters" do
      meter = build(:meter, meter_type: :production)
      expect(meter.sign_multiplier).to eq(1)
    end

    it "returns 1 for bank meters" do
      meter = build(:meter, meter_type: :bank)
      expect(meter.sign_multiplier).to eq(1)
    end
  end
end
