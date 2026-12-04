class GroupMembersController < ApplicationController
  def create
    group = Group.find(params[:group_id])

    if Current.user.guest?
      return redirect_to group_path(group),
                         alert: "参加申請には会員登録が必要です。",
                         status: :see_other
    end

    group.group_members.create_or_find_by!(user: Current.user)
    redirect_to group_path(group), status: :see_other
  end

  def update
    group = Group.find(params[:group_id])
    return head :forbidden unless group.creator_id == Current.user.id

    status = params[:status]
    return head 422 unless %w[approved rejected].include?(status)

    updated_count = group.group_members.pending.where(id: params[:id]).update_all(
      status: GroupMember.statuses.fetch(status),
      updated_at: Time.current
    )

    if updated_count == 1
      redirect_to group_path(group), notice: "参加申請を処理しました。", status: :see_other
    else
      redirect_to group_path(group), alert: "処理できる参加申請が見つかりませんでした。", status: :see_other
    end
  end
end
