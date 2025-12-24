# frozen_string_literal: true

class TradingStrategy < ApplicationRecord
  validates :name, presence: true
  validates :strategy_type, presence: true
  validates :user_id, presence: true

  belongs_to :user
  has_many :strategy_executions, dependent: :destroy

  scope :active, -> { where(is_active: true) }
  scope :by_type, ->(type) { where(strategy_type: type) }
  scope :for_user, ->(user) { where(user: user) }
end
