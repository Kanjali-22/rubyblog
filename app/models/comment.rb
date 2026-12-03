class Comment < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze

  belongs_to :post
  belongs_to :user

  validates :content, presence: true, length: { minimum: 2, maximum: 5_000 }
  validates :status, inclusion: { in: STATUSES }

  scope :approved, -> { where(status: "approved") }
end