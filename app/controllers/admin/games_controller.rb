class Admin
  class GamesController < BaseController
    def index
      @games = Game.order(:title, :id)
    end

    def new
      @game = Game.new
    end

    def create
      attributes = params.expect(game: %i[title genre released_on synopsis cover])
      cover = attributes.delete(:cover)
      @game = Game.new(attributes.merge(slug: "game-#{SecureRandom.uuid}"))
      @game.cover.attach(cover) if cover.is_a?(ActionDispatch::Http::UploadedFile)

      if @game.save
        redirect_to game_path(@game.slug), notice: "ゲームを登録しました。", status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def destroy
      Game.find(params[:id]).destroy!

      redirect_to admin_games_path, notice: "ゲームを削除しました。", status: :see_other
    end
  end
end
