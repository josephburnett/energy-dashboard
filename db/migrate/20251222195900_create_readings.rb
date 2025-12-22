class CreateReadings < ActiveRecord::Migration[8.0]
  def change
    create_table :readings do |t|
      t.references :meter, null: false, foreign_key: true
      t.datetime :timestamp, null: false
      t.decimal :value_abs, precision: 15, scale: 4
      t.decimal :value_rel, precision: 15, scale: 4
      t.string :who, null: false
      t.decimal :confidence, precision: 3, scale: 2, null: false, default: 1.0

      t.timestamps
    end

    add_index :readings, :timestamp
    add_index :readings, [:meter_id, :timestamp]
  end
end
