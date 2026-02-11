class Message < ApplicationRecord
  belongs_to :code_review

  validates :role, presence: true, inclusion: { in: %w[user assistant system] }
  validates :content, presence: true

  scope :chronological, -> { order(created_at: :asc) }
  scope :conversation, -> { where(role: %w[user assistant]).chronological }
end
