class GamesController < ApplicationController
  allow_unauthenticated_access only: %i[index show cover]

  def index
    @games = Game.with_attached_cover.order(released_on: :desc, id: :desc)
  end

  def show
    @game = Game.find_by!(slug: params[:slug])
  end

  def cover
    blob = Game.find_by!(slug: params[:slug]).cover.blob
    return head :not_found unless blob

    send_data blob.download, type: blob.content_type, filename: blob.filename.to_s, disposition: "inline"
  rescue ActiveStorage::FileNotFoundError
    head :not_found
  end
end
