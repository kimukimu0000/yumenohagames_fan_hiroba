# 参加申請と承認・拒否を処理する。GroupMemberにユーザーとグループの組み合わせを記録する。
class GroupMembersController < ApplicationController
  # ゲスト以外の会員から申請を受け付ける。同じユーザーとグループの申請は既存レコードを再利用する。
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

  # 作成者だけが承認待ち申請を承認・拒否できる。更新条件にもpendingを含め、処理済み申請の再変更を防ぐ。
  def update
    group = Group.find(params[:group_id])
    return head :forbidden unless group.creator_id == Current.user.id

    status = params[:status]
    return head 422 unless %w[approved rejected].include?(status)

    # pendingという条件をUPDATEにも含め、同じ申請の処理が重なった場合も状態を再確認する。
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
