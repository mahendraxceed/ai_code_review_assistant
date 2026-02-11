class AddTokenUsageToCodeReviews < ActiveRecord::Migration[8.0]
  def change
    add_column :code_reviews, :prompt_tokens, :integer
    add_column :code_reviews, :completion_tokens, :integer
    add_column :code_reviews, :total_tokens, :integer
  end
end
