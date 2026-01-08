class PeriodicFee < ApplicationRecord
  belongs_to :merchant

  validates :frequency, presence: true, inclusion: { in: ::FeeFrequency::ALL }
  # Payment will be done in another task so no payment reference is needed here
  validates :amount, presence: true
  validates :period_start, presence: true
  validates :period_end, presence: true, comparison: { greater_than_or_equal_to: :period_start }
end
