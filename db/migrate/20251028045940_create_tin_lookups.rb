class CreateTinLookups < ActiveRecord::Migration[8.1]
  def change
    create_table :tin_lookups do |t|
      t.string :business_name

      t.timestamps
    end

    add_index :tin_lookups, :business_name
  end
end
