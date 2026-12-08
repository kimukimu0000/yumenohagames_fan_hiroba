class CreatePostTags < ActiveRecord::Migration[8.1]
  def change
    create_table :tags do |t|
      t.string :name, null: false
      t.string :normalized_name, null: false
      t.index :normalized_name, unique: true
    end

    create_table :post_taggings do |t|
      t.references :post, null: false, foreign_key: true, index: false
      t.references :tag, null: false, foreign_key: true
      t.index %i[post_id tag_id], unique: true
    end
  end
end
