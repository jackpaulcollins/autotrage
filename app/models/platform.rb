# frozen_string_literal: true

class Platform < ApplicationRecord
  validates :name, presence: true, uniqueness: true

  has_many :markets, dependent: :destroy
  has_many :positions, dependent: :destroy
  has_many :trades, dependent: :destroy

  scope :active, -> { where(is_active: true) }
end
