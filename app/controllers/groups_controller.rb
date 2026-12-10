class GroupsController < ApplicationController
  before_action :require_member, only: :create

  def index
    @group = Group.new
    load_groups
  end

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

  def load_groups
    @keyword = params[:q].to_s.strip
    @groups = Group.search_by_name(@keyword)
                   .includes(:creator)
                   .order(created_at: :desc, id: :desc)

    @memberships_by_group_id = GroupMember
      .where(user: Current.user, group_id: @groups.reorder(nil).select(:id))
      .index_by(&:group_id)
  end

  def group_params
    params.require(:group).permit(:name, :description)
  end

  def require_member
    if Current.user.guest?
      redirect_to groups_path, alert: "グループの作成には会員登録が必要です。", status: :see_other
    end
  end
end
