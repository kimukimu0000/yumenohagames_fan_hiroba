# トップとサイト紹介の表示に対応するコントローラー。
class HomesController < ApplicationController
  allow_unauthenticated_access only: %i[top about]

  def top
  end

  def about
  end
end
