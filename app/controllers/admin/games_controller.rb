# 管理者のゲーム一覧・登録・削除。登録フォームの画像をActive Storageに添付する。
class Admin
  class GamesController < BaseController
    # 管理対象の全ゲームをタイトル順で取得する。
    def index
      @games = Game.order(:title, :id)
    end

    # ゲーム登録用の空のモデルを用意する。
    def new
      @game = Game.new
    end

    # 許可した項目とカバー画像を受け取り、URLに使うslugはUUIDで作る。検証成功後に公開詳細へ移動する。
    def create
      # 他のフォームと同じStrong Parametersの記法で、許可した項目だけを受け取る。
      attributes = params.require(:game).permit(:title, :genre, :released_on, :synopsis, :cover)
      cover = attributes.delete(:cover)
      @game = Game.new(attributes.merge(slug: "game-#{SecureRandom.uuid}"))
      @game.cover.attach(cover) if cover.is_a?(ActionDispatch::Http::UploadedFile)

      if @game.save
        redirect_to game_path(@game.slug), notice: "ゲームを登録しました。", status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    # ゲームを削除する。posts.game_idの外部キー設定により、関連投稿は残して作品への参照を外す。
    def destroy
      Game.find(params[:id]).destroy!

      redirect_to admin_games_path, notice: "ゲームを削除しました。", status: :see_other
    end
  end
end
