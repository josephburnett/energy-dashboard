class User < ApplicationRecord
  has_secure_password

  validates :username, presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: 3, maximum: 50 }
  validates :password, length: { minimum: 6 }, on: :create

  before_save :downcase_username

  private

  def downcase_username
    self.username = username.downcase
  end
end
