class CreateBrands < ActiveRecord::Migration[8.0]
  def change
    create_table :brands do |t|
      t.string :name
      t.text :description
      t.string :color

      t.timestamps
    end
  end
end
