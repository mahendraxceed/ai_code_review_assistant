class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.references :code_review, null: false, foreign_key: true
      t.string :role, null: false  # "user", "assistant", "system"
      t.text :content, null: false
      t.integer :prompt_tokens
      t.integer :completion_tokens
      t.integer :total_tokens

      t.timestamps
    end

    add_index :messages, [:code_review_id, :created_at]
  end
end
