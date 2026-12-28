# アプリ全体のRails設定。環境ごとの上書きはconfig/environments内にある。
require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module YumenohagamesFanHiroba
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # DBの日時を画面で扱うときは日本時間へ変換する。保存する日時の基準はRailsの既定値に従う。
    config.time_zone = "Tokyo"

    # モデル名・項目名・標準の検証エラーをconfig/locales/ja.ymlから読み込む。
    config.i18n.default_locale = :ja

    # Post images are served through the authenticated PostsController.
    # 画像の標準公開ルートを無効化。投稿画像は認証付きimage、ゲームのカバーは公開coverアクションから配信する。
    config.active_storage.draw_routes = false

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
