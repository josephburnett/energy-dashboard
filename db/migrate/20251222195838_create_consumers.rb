class CreateConsumers < ActiveRecord::Migration[8.0]
  def change
    create_table :consumers do |t|
      t.string :name, null: false
      t.json :properties, default: {}

      t.timestamps
    end

    add_index :consumers, :name
  end
end
