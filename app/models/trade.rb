# frozen_string_literal: true

class Trade < ApplicationRecord
  validates :platform_id, presence: true
  validates :market_id, presence: true
  validates :side, presence: true, inclusion: { in: %w[yes no] }
  validates :action, presence: true, inclusion: { in: %w[buy sell] }
  validates :status, inclusion: { in: %w[pending filled partially_filled cancelled rejected] }
  validates :platform_order_id, uniqueness: { scope: :platform_id }

  belongs_to :platform
  belongs_to :market
  belongs_to :strategy_execution, optional: true

  scope :filled, -> { where(status: "filled") }
  scope :pending, -> { where(status: "pending") }
  scope :for_platform, ->(platform) { where(platform: platform) }
  scope :by_side, ->(side) { where(side: side) }
  scope :from_strategy_execution, ->(execution) { where(strategy_execution: execution) }
end
