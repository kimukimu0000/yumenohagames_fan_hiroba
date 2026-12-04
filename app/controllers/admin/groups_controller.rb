class Admin
  class GroupsController < BaseController
    def index
      @groups = Group.includes(:creator).order(created_at: :desc, id: :desc)
    end

    def destroy
      group = Group.find(params[:id])
      group.destroy!

      redirect_to admin_groups_path,
                  notice: "グループを削除しました。",
                  status: :see_other
    end
  end
end
