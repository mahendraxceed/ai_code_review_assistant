class CreateCodeReviews < ActiveRecord::Migration[8.0]
  def change
    create_table :code_reviews do |t|
      t.string :title, null: false
      t.string :language, null: false, default: "ruby"
      t.text :code, null: false
      t.text :feedback
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
