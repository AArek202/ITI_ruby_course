class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    unless table_exists?(:articles)
      create_table :articles do |t|
        t.string :title
        t.text :body
        t.references :user, null: false, foreign_key: true
        t.integer :reports_count, default: 0
        t.boolean :archived, default: false

        t.timestamps
      end
    end
  end
end
