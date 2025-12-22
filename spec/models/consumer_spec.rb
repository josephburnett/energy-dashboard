require "rails_helper"

RSpec.describe Consumer, type: :model do
  describe "validations" do
    it { should validate_presence_of(:name) }
  end

  describe "associations" do
    it { should have_many(:meters).dependent(:nullify) }
    it { should have_many(:readings).through(:meters) }
  end

  describe "property helpers" do
    let(:consumer) { create(:consumer, properties: { "square_feet" => 10000, "occupants" => 50, "operating_hours" => 2400 }) }

    it "returns square_feet as float" do
      expect(consumer.square_feet).to eq(10000.0)
    end

    it "returns occupants as integer" do
      expect(consumer.occupants).to eq(50)
    end

    it "returns operating_hours as float" do
      expect(consumer.operating_hours).to eq(2400.0)
    end

    it "returns nil for missing properties" do
      consumer.properties = {}
      expect(consumer.square_feet).to be_nil
    end

    it "returns property_value for any key" do
      expect(consumer.property_value("square_feet")).to eq(10000)
    end
  end
end
