class RenamePostImageAttachments < ActiveRecord::Migration[8.1]
  class Attachment < ActiveRecord::Base
    self.table_name = "active_storage_attachments"
  end

  def up
    post_attachments.where(name: "image").update_all(name: "images")
  end

  def down
    attachments = post_attachments.where(name: "images")
    if attachments.group(:record_id).having("COUNT(*) > 1").exists?
      raise ActiveRecord::IrreversibleMigration, "複数の画像がある投稿は1枚用の形式に戻せません。"
    end

    attachments.update_all(name: "image")
  end

  private

  def post_attachments
    Attachment.where(record_type: "Post")
  end
end
