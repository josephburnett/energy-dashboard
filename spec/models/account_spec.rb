require "rails_helper"

RSpec.describe Account, type: :model do
  describe "validations" do
    it { should validate_presence_of(:name) }
  end

  describe "associations" do
    it { should have_many(:meters).dependent(:destroy) }
    it { should have_many(:readings).through(:meters) }
  end

  describe "factory" do
    it "creates a valid account" do
      account = build(:account)
      expect(account).to be_valid
    end
  end
end
