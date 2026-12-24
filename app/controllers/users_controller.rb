# 会員登録・検索・詳細・マイページを担当する。プロフィール変更と退会の対象はCurrent.user。
class UsersController < ApplicationController
  allow_unauthenticated_access only: %i[new create]
  before_action :restrict_guest_account, only: %i[edit update destroy]

  # 表示名で検索し、共通ゲストアカウントを結果から除く。
  def index
    @keyword = params[:keyword].to_s.strip
    @users = User.search_by_name(@keyword).where(guest: false).order(:name, :id)
  end

  # 会員登録フォームの空のUserを用意する。
  def new
    @user = User.new
  end

  # 登録項目をモデルへ渡し、入力検証に成功したらログイン画面へ進む。
  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to new_session_path,
                  notice: "会員登録が完了しました。ログインしてください。",
                  status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end

# Current.userの会員情報と自分の投稿を取得する。
def mypage
  @user = Current.user
  @posts = @user.posts.order(created_at: :desc)
end

  # 指定された会員の情報と、その会員が作成した投稿を取得する。
  def show
    @user = User.find(params[:id])
    @posts = @user.posts.order(created_at: :desc)
  end

# ログイン中の会員をプロフィール編集フォームに渡す。
def edit
  @user = Current.user
end

# 自分の名前とメールアドレスを更新する。変更できる項目はprofile_paramsで限定する。
def update
  @user = Current.user

  if @user.update(profile_params)
    redirect_to mypage_path,
                notice: "ユーザー情報を更新しました。",
                status: :see_other
  else
    render :edit, status: :unprocessable_entity
  end
end


# 自分のアカウントと関連データを削除して、セッションも終了する。
def destroy
  @user = Current.user
  @user.destroy!

  terminate_session
  reset_session

  redirect_to signup_path,
              notice: "退会しました。ご利用ありがとうございました。",
              status: :see_other
end

  private

  # 共有ゲストアカウントのプロフィール変更や退会を止める。
  def restrict_guest_account
  return unless Current.user.guest?

  redirect_to mypage_path,
              alert: "ゲストユーザーは情報の変更・退会ができません。",
              status: :see_other
end

# プロフィール更新で許可する項目は名前とメールアドレス。
def profile_params
  params.require(:user).permit(:name, :email_address)
end

  # 新規登録で許可する項目を列挙し、管理用の状態などが入力から書き換わることを防ぐ。
  def user_params
    params.require(:user).permit(
      :name,
      :email_address,
      :password,
      :password_confirmation
    )
  end
end
