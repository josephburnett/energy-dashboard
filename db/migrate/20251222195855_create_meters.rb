class CreateMeters < ActiveRecord::Migration[8.0]
  def change
    create_table :meters do |t|
      t.string :name, null: false
      t.integer :meter_type, null: false, default: 0
      t.boolean :canonical, null: false, default: true
      t.references :account, null: false, foreign_key: true
      t.references :consumer, null: true, foreign_key: true

      t.timestamps
    end

    add_index :meters, :meter_type
    add_index :meters, :canonical
    add_index :meters, [:account_id, :canonical]
  end
end
