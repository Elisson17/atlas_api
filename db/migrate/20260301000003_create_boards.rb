class CreateBoards < ActiveRecord::Migration[8.0]
  def change
    create_table :boards do |t|
      t.string :name, null: false
      t.text :description
      t.integer :board_type, default: 0, null: false
      t.string :invite_code
      t.references :owner, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :boards, :invite_code, unique: true
  end
end
