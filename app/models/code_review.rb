class CodeReview < ApplicationRecord
  enum :status, { pending: 0, processing: 1, completed: 2, failed: 3 }

  has_many :messages, dependent: :destroy

  validates :title, presence: true
  validates :code, presence: true
  validates :language, presence: true

  # Check if the conversation has been initialized with the review context
  def conversation_started?
    messages.exists?
  end
end
