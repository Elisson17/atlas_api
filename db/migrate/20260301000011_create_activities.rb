class CreateActivities < ActiveRecord::Migration[8.0]
  def change
    create_table :activities do |t|
      t.references :card, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :action, null: false
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    add_index :activities, [ :card_id, :created_at ]
  end
end
