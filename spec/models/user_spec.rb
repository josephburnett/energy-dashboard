require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { should validate_presence_of(:username) }
    it { should validate_uniqueness_of(:username).case_insensitive }
    it { should validate_length_of(:username).is_at_least(3).is_at_most(50) }
    it { should validate_length_of(:password).is_at_least(6).on(:create) }
  end

  describe "has_secure_password" do
    it "authenticates with correct password" do
      user = create(:user, password: "password123")
      expect(user.authenticate("password123")).to eq(user)
    end

    it "does not authenticate with incorrect password" do
      user = create(:user, password: "password123")
      expect(user.authenticate("wrongpassword")).to be_falsey
    end
  end

  describe "username normalization" do
    it "downcases username before save" do
      user = create(:user, username: "TestUser")
      expect(user.username).to eq("testuser")
    end
  end
end
