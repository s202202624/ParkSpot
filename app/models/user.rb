class User < ApplicationRecord
  has_secure_password
  has_many :parking_requests, dependent: :restrict_with_error
  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
  validates :role, inclusion: { in: %w[student staff admin] }
  def admin? = role == 'admin'
end
