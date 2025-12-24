# frozen_string_literal: true

class Market < ApplicationRecord
  validates :platform_id, presence: true
  validates :event_id, presence: true
  validates :platform_market_id, presence: true, uniqueness: { scope: :platform_id }
  validates :status, inclusion: { in: %w[active closed resolved cancelled] }

  belongs_to :platform
  belongs_to :event
  has_many :positions, dependent: :destroy
  has_many :trades, dependent: :destroy
  has_many :strategy_executions, dependent: :destroy

  scope :active, -> { where(status: "active") }
  scope :for_platform, ->(platform) { where(platform: platform) }
  scope :by_event_type, ->(type) { joins(:event).where(events: { event_type: type }) }
end
