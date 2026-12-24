# 自動テスト。主な確認項目は「seed creates related demo records once and authenticates demo users」「seed preserves existing profiles passwords posts and unrelated records」「production seed makes no database changes」。
require "test_helper"

class DevelopmentSeedsTest < ActiveSupport::TestCase
  test "seed creates related demo records once and authenticates demo users" do
    assert_difference({ "User.count" => 3, "Post.count" => 3, "Comment.count" => 3 }) do
      load_seeds
    end

    assert_no_difference [ "User.count", "Post.count", "Comment.count" ] do
      load_seeds
    end

    first_user = User.find_by!(email_address: "seed-player-1@example.com")
    second_user = User.find_by!(email_address: "seed-player-2@example.com")
    reader = User.find_by!(email_address: "seed-reader@example.com")

    [ first_user, second_user, reader ].each do |user|
      assert user.authenticate("seedpass123")
      assert_not user.guest?
    end
    assert_equal 2, first_user.posts.count
    assert_equal 1, second_user.posts.count
    assert_empty reader.posts

    post = first_user.posts.find_by!(title: "【seed】はじめての冒険")
    assert_equal [ first_user.id, second_user.id ].sort, post.comments.pluck(:user_id).sort
  end

  test "seed preserves existing profiles passwords posts and unrelated records" do
    existing_user = User.create!(
      email_address: "seed-player-1@example.com",
      name: "変更後の確認ユーザー",
      password: "existingpass123",
      password_confirmation: "existingpass123"
    )
    existing_post = existing_user.posts.create!(title: "【seed】はじめての冒険", body: "編集した本文")
    other_user = users(:one)
    other_post = posts(:one)
    profile_before = other_user.attributes
    post_before = other_post.attributes
    digest_before = existing_user.password_digest

    load_seeds

    assert_equal "変更後の確認ユーザー", existing_user.reload.name
    assert_equal digest_before, existing_user.password_digest
    assert existing_user.authenticate("existingpass123")
    assert_equal "編集した本文", existing_post.reload.body
    assert_equal profile_before, other_user.reload.attributes
    assert_equal post_before, other_post.reload.attributes
  end

  test "production seed makes no database changes" do
    assert_no_difference [ "User.count", "Post.count", "Comment.count", "Session.count" ] do
      previous_environment = Rails.env
      begin
        Rails.env = "production"
        load_seeds
      ensure
        Rails.env = previous_environment
      end
    end
  end

  test "a failed seed rolls back its newly created records" do
    reject_creation = -> { throw :abort }
    Post.set_callback(:create, :before, reject_creation)

    assert_no_difference [ "User.count", "Post.count", "Comment.count" ] do
      assert_raises(ActiveRecord::RecordNotSaved) { load_seeds }
    end
  ensure
    Post.skip_callback(:create, :before, reject_creation)
  end

  private

  def load_seeds
    capture_io { Rails.application.load_seed }
  end
end
