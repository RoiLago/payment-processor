class Merchant < ApplicationRecord
  has_many :orders, dependent: :destroy
  has_many :payments, dependent: :destroy

  validates :external_id, presence: true
  validates :reference, presence: true, uniqueness: true
  validates :email, presence: true
  validates :live_on, presence: true
  validates :disbursement_frequency, presence: true, inclusion: { in: DisbursementFrequency::ALL }
  validates :minimum_monthly_fee, numericality: { greater_than_or_equal_to: 0 }
end
