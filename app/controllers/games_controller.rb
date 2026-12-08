class GamesController < ApplicationController
  allow_unauthenticated_access only: %i[index show]

  def index
    @games = Game.order(released_on: :desc, id: :desc)
  end

  def show
    @game = Game.find_by!(slug: params[:slug])
  end
end
