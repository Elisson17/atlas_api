class CreateCards < ActiveRecord::Migration[8.0]
  def change
    create_table :cards do |t|
      t.references :column, null: false, foreign_key: true
      t.references :creator, null: false, foreign_key: { to_table: :users }
      t.references :assignee, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.text :description
      t.integer :priority
      t.integer :position, null: false
      t.date :start_date
      t.date :due_date

      t.timestamps
    end

    add_index :cards, [ :column_id, :position ]
  end
end
