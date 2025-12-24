# frozen_string_literal: true

class Position < ApplicationRecord
  validates :platform_id, presence: true
  validates :market_id, presence: true
  validates :side, presence: true, inclusion: { in: %w[yes no] }

  # Ensure only one position per platform, market, and side combination
  validates :platform_id,
            uniqueness: { scope: %i[market_id side],
                          message: "position already exists for this platform, market, and side" }

  belongs_to :platform
  belongs_to :market

  scope :for_platform, ->(platform) { where(platform: platform) }
  scope :by_side, ->(side) { where(side: side) }
end
