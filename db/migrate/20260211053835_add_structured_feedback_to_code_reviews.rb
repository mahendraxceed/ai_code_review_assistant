class AddStructuredFeedbackToCodeReviews < ActiveRecord::Migration[8.0]
  def change
    add_column :code_reviews, :structured_feedback, :jsonb
    add_column :code_reviews, :overall_score, :integer
  end
end
