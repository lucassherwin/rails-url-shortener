class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :short_urls, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true
  validates :first_name, :last_name, :username, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end
end
