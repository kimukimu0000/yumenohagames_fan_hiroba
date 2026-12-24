# 未ログインでも閲覧できるゲーム一覧・詳細とカバー画像の配信。URLのslugでゲームを探す。
class GamesController < ApplicationController
  allow_unauthenticated_access only: %i[index show cover]

  # カバー画像の関連をまとめて読み込み、発売日の新しいゲームから表示する。
  def index
    @games = Game.with_attached_cover.order(released_on: :desc, id: :desc)
  end

  # URLのslugに一致する作品を取得する。存在しなければ404になる。
  def show
    @game = Game.find_by!(slug: params[:slug])
  end

  # 公開ゲームのカバーを専用URLで返す。保存先にファイルがなければ404を返す。
  def cover
    blob = Game.find_by!(slug: params[:slug]).cover.blob
    return head :not_found unless blob

    send_data blob.download, type: blob.content_type, filename: blob.filename.to_s, disposition: "inline"
  rescue ActiveStorage::FileNotFoundError
    head :not_found
  end
end
