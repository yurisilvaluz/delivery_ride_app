class CreateRequests < ActiveRecord::Migration[8.0]
  def change
    create_table :requests do |t|
      t.integer :user_id
      t.string :start_address
      t.string :destination_address
      t.text :item_description
      t.datetime :request_time
      t.decimal :estimated_value
      t.string :request_type

      t.timestamps
    end
  end
end
