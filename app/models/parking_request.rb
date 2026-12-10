class ParkingRequest < ApplicationRecord
  SPOTS = %w[V01 V02 V03 V04 V05].freeze
  belongs_to :user
  validates :kind, inclusion: { in: %w[permit visitor] }
  validates :status, inclusion: { in: %w[pending approved rejected] }
  validates :plate, presence: true, length: { maximum: 20 }
  validates :visit_date, presence: true, if: :visitor?
  validates :spot, inclusion: { in: SPOTS }, if: :visitor?
  validate :future_visit, on: :create
  validate :spot_available, if: :visitor?
  before_validation :normalize_fields
  def visitor? = kind == 'visitor'
  private
  def normalize_fields
    self.plate = plate.to_s.strip.upcase
    unless visitor?
      self.spot = nil
      self.visit_date = nil
    end
  end
  def future_visit
    if visitor? && visit_date && visit_date < Date.current
      errors.add(:visit_date, 'cannot be in the past')
    end
  end
  def spot_available
    return if status == 'rejected' || visit_date.blank? || spot.blank?
    occupied = self.class.where(kind: 'visitor', visit_date: visit_date, spot: spot, status: %w[pending approved]).where.not(id: id)
    errors.add(:spot, 'is already reserved for that date') if occupied.exists?
  end
end
