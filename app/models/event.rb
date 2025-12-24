# frozen_string_literal: true

class Event < ApplicationRecord
  validates :home_team_id, presence: true
  validates :away_team_id, presence: true
  validates :status, inclusion: { in: %w[scheduled live completed cancelled] }

  belongs_to :home_team, class_name: "Team"
  belongs_to :away_team, class_name: "Team"
  has_many :markets, dependent: :destroy

  scope :scheduled, -> { where(status: "scheduled") }
  scope :live, -> { where(status: "live") }
  scope :completed, -> { where(status: "completed") }
  scope :by_event_type, ->(type) { where(event_type: type) }
end
