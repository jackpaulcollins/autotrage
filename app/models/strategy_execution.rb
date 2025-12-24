# frozen_string_literal: true

class StrategyExecution < ApplicationRecord
  validates :trading_strategy_id, presence: true
  validates :market_id, presence: true
  validates :status, inclusion: { in: %w[pending executed failed] }

  belongs_to :trading_strategy
  belongs_to :market
  has_many :trades, dependent: :nullify

  scope :pending, -> { where(status: "pending") }
  scope :executed, -> { where(status: "executed") }
  scope :failed, -> { where(status: "failed") }
end
