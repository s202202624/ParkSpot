class CreateParkingRequests < ActiveRecord::Migration[7.2]
  def change
    create_table :parking_requests do |t|
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :plate, null: false
      t.date :visit_date
      t.string :spot
      t.string :status, null: false, default: 'pending'
      t.timestamps
    end
    add_index :parking_requests, [:visit_date, :spot], unique: true,
      where: "kind = 'visitor' AND status IN ('pending', 'approved')", name: 'unique_active_visitor_spot'
  end
end
