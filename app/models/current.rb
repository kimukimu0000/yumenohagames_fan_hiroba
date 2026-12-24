# 現在のリクエストのSessionを保持し、Current.userとしてログイン中の会員を参照できるようにする。
class Current < ActiveSupport::CurrentAttributes
  attribute :session
  delegate :user, to: :session, allow_nil: true
end
