# 管理者によるグループ一覧と削除。参加記録の削除はDBの外部キー設定も参照する。
class Admin
  class GroupsController < BaseController
    # 作成者を事前取得してグループの管理一覧を表示する。
    def index
      @groups = Group.includes(:creator).order(created_at: :desc, id: :desc)
    end

    # グループを削除し、管理一覧へ戻る。group_membersはDBの外部キーにより削除される。
    def destroy
      group = Group.find(params[:id])
      group.destroy!

      redirect_to admin_groups_path,
                  notice: "グループを削除しました。",
                  status: :see_other
    end
  end
end
