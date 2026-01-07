class Merchant < ApplicationRecord
  has_many :orders, dependent: :destroy
  has_many :payments, dependent: :destroy

  validates :external_id, presence: true
  validates :reference, presence: true, uniqueness: true
  validates :email, presence: true
  validates :live_on, presence: true
  validates :disbursement_frequency, presence: true
  validates :minimum_monthly_fee, numericality: { greater_than_or_equal_to: 0 }

  def payable_at_date?(date)
    case disbursement_frequency
    when "DAILY"
      true
    when "WEEKLY"
      date.wday == live_on.wday
    else
      false
    end
  end

  # todo configurable disbursement amounts and periods
  def disbursement_period_for(date)
    # todo test
    case disbursement_frequency
    when "DAILY"
      date..date
    when "WEEKLY"
      week_start = date.beginning_of_week(:sunday)
      week_end   = date.end_of_week(:saturday)
      week_start..week_end
    else
      # todo throw error?
      date..date
    end
  end
end
