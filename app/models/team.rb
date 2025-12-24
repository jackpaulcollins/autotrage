# frozen_string_literal: true

class Team < ApplicationRecord
  validates :league, presence: true
  validates :name, presence: true, uniqueness: { scope: :league }

  has_many :home_events, class_name: "Event", foreign_key: "home_team_id", dependent: :destroy
  has_many :away_events, class_name: "Event", foreign_key: "away_team_id", dependent: :destroy

  def events
    Event.where(id: home_events.select(:id))
         .or(Event.where(id: away_events.select(:id)))
  end

  scope :by_league, ->(league) { where(league: league) }
end
