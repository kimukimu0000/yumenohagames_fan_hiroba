# 自動テスト。主な確認項目は「画像3枚を付けた投稿を作成しログイン中に表示できる」「本文だけの更新や画像の追加で既存画像が残り1枚ずつ削除できる」「画像形式が無効な追加と同時に削除を指定しても保存済みの画像が残る」。
require "test_helper"

class PostImagesTest < ActionDispatch::IntegrationTest
  PNG = Base64.strict_decode64(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVQI12NgaGAAAAEEAIGh1dj6AAAAAElFTkSuQmCC"
  ).freeze

  setup do
    @owner = users(:one)
    @entry = posts(:one)
    post session_path, params: { email_address: @owner.email_address, password: "password" }
  end

  test "画像3枚を付けた投稿を作成しログイン中に表示できる" do
    get new_post_path
    assert_select "form[enctype='multipart/form-data'] input[type='file'][name='post[images][]'][multiple]"

    uploads = %w[first.png second.png third.png].map { |filename| upload(filename: filename) }
    post posts_path, params: { post: { title: "画像付きの投稿", body: "本文", images: uploads } }

    entry = Post.find_by!(title: "画像付きの投稿")
    assert_redirected_to post_path(entry)
    follow_redirect!
    assert_equal %w[first.png second.png third.png], attachment_names(entry)
    entry.images_attachments.each do |attachment|
      assert_select "img[src=?]", image_post_path(entry, attachment_id: attachment.id), count: 1
    end

    get image_post_path(entry)
    assert_response :success
    assert_equal "image/png", response.media_type
    assert_equal PNG, response.body.b

    delete session_path
    get image_post_path(entry, attachment_id: entry.images_attachments.first.id)
    assert_redirected_to new_session_path
  end

  test "本文だけの更新や画像の追加で既存画像が残り1枚ずつ削除できる" do
    patch post_path(@entry), params: { post: { images: [ upload ] } }
    assert_redirected_to post_path(@entry)
    original = @entry.reload.images_attachments.first

    get edit_post_path(@entry)
    assert_select "img[src=?]", image_post_path(@entry, attachment_id: original.id), count: 1
    assert_select "input[type='checkbox'][name='post[remove_image_ids][]'][value=?]", original.id.to_s

    patch post_path(@entry), params: { post: { body: "本文を編集" } }
    assert_redirected_to post_path(@entry)
    assert_equal [ original.id ], @entry.reload.images_attachments.ids

    patch post_path(@entry), params: { post: { images: [ upload(filename: "extra.png") ] } }
    assert_redirected_to post_path(@entry)
    assert_equal %w[image.png extra.png], attachment_names(@entry.reload)

    patch post_path(@entry), params: {
      post: { remove_image_ids: [ original.id.to_s ], images: [ upload(filename: "replacement.png") ] }
    }
    assert_redirected_to post_path(@entry)
    assert_equal %w[extra.png replacement.png], attachment_names(@entry.reload)
    follow_redirect!
    assert_select "img[src=?]", image_post_path(@entry, attachment_id: original.id), count: 0
    get image_post_path(@entry, attachment_id: original.id)
    assert_response :not_found
  end

  test "画像形式が無効な追加と同時に削除を指定しても保存済みの画像が残る" do
    patch post_path(@entry), params: { post: { images: [ upload ] } }
    original = @entry.reload.images_attachments.first

    patch post_path(@entry), params: {
      post: { remove_image_ids: [ original.id.to_s ], images: [ upload(content: "画像以外のデータ") ] }
    }

    assert_response :unprocessable_entity
    assert_select "[role='alert'] li", "画像はJPEG・PNG・WebPのみ添付できます。"
    assert_select "input[type='checkbox'][checked][value=?]", original.id.to_s
    assert_equal [ original.id ], @entry.reload.images_attachments.ids
  end

  test "追加後の合計が4枚になる更新は保存できない" do
    patch post_path(@entry), params: { post: { images: [ upload ] } }
    original = @entry.reload.images_attachments.first

    assert_no_difference "ActiveStorage::Attachment.count" do
      patch post_path(@entry), params: { post: { images: Array.new(3) { upload } } }
    end

    assert_response :unprocessable_entity
    assert_select "[role='alert'] li", "画像は最大3枚まで添付できます。"
    assert_equal [ original.id ], @entry.reload.images_attachments.ids
  end

  test "1枚でも5MBを超える画像を添付した投稿は作成できない" do
    oversized_image = PNG.ljust(Post::IMAGE_MAX_SIZE + 1, "\0")

    assert_no_difference "Post.count" do
      post posts_path, params: {
        post: { title: "大きな画像", body: "本文", images: [ upload, upload(content: oversized_image) ] }
      }
    end

    assert_response :unprocessable_entity
    assert_select "[role='alert'] li", "画像は1枚5MB以内にしてください。"
  end

  test "他のユーザーの投稿の画像は変更できない" do
    another_post = posts(:two)

    patch post_path(another_post), params: { post: { images: [ upload ] } }

    assert_response :not_found
    assert_not another_post.reload.images.attached?
  end

  test "別の投稿の画像はその投稿以外のURLで取得したり削除したりできない" do
    patch post_path(@entry), params: { post: { images: [ upload ] } }
    attachment = @entry.reload.images_attachments.first

    get image_post_path(posts(:two), attachment_id: attachment.id)
    assert_response :not_found

    delete session_path
    post session_path, params: { email_address: users(:two).email_address, password: "password" }
    patch post_path(posts(:two)), params: { post: { remove_image_ids: [ attachment.id.to_s ] } }
    assert_redirected_to post_path(posts(:two))
    assert_equal [ attachment.id ], @entry.reload.images_attachments.ids
  end

  private

  def attachment_names(post)
    post.images_attachments.order(:id).map { |attachment| attachment.filename.to_s }
  end

  def upload(content: PNG, filename: "image.png")
    Rack::Test::UploadedFile.new(StringIO.new(content), "image/png", original_filename: filename)
  end
end
