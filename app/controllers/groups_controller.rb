# グループ一覧・作成・詳細。承認済みメンバーの投稿と、作成者向けの申請一覧を用意する。
class GroupsController < ApplicationController
  before_action :require_member, only: :create

  # 空の作成フォームと、検索条件に一致するグループ一覧を用意する。
  def index
    @group = Group.new
    load_groups
  end

  # 作成者をCurrent.userに決め、モデルの検証を通ったグループを保存する。
  def create
    @group = Group.new(group_params)
    @group.creator = Current.user

    if @group.save
      redirect_to groups_path, notice: "グループを作成しました。", status: :see_other
    else
      load_groups
      render :index, status: 422
    end
  end

  # 自分の参加状況を取得する。承認済みの会員には参加メンバーの投稿、作成者には申請一覧も渡す。
  def show
    @group = Group.find(params[:id])
    @membership = @group.group_members.find_by(user: Current.user)

    if @membership&.approved? && !Current.user.guest?
      approved_user_ids = @group.group_members.approved.select(:user_id)
      @member_posts = Post.where(user_id: approved_user_ids)
                          .preload(:user, :tags)
                          .order(created_at: :desc, id: :desc)
    end

    if @group.creator_id == Current.user.id
      @pending_memberships = @group.group_members.pending.includes(:user).order(:created_at, :id)
    end
  end

  private

  # グループ名で検索し、自分の申請状態をグループIDで引ける形にまとめる。
  def load_groups
    @keyword = params[:q].to_s.strip
    @groups = Group.search_by_name(@keyword)
                   .includes(:creator)
                   .order(created_at: :desc, id: :desc)

    @memberships_by_group_id = GroupMember
      .where(user: Current.user, group_id: @groups.reorder(nil).select(:id))
      .index_by(&:group_id)
  end

  # フォームから変更できる項目を名前と説明に限定する。
  def group_params
    params.require(:group).permit(:name, :description)
  end

  # グループ作成ではゲストを一覧へ戻し、会員登録が必要なことを通知する。
  def require_member
    if Current.user.guest?
      redirect_to groups_path, alert: "グループの作成には会員登録が必要です。", status: :see_other
    end
  end
end
