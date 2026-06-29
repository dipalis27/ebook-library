class CreateEbooks < ActiveRecord::Migration[7.1]
  def change
    create_table :ebooks do |t|
      t.string :title, null: false
      t.string :author
      t.string :original_filename, null: false
      t.string :file_type, null: false
      t.bigint :file_size, null: false, default: 0
      t.integer :last_read_page, null: false, default: 1

      t.timestamps
    end

    add_index :ebooks, :title
    add_index :ebooks, :author
    add_index :ebooks, :file_type
  end
end
