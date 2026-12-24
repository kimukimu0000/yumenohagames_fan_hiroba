# ゲームの初期データ。slugで既存レコードを探すため、再実行時は同じゲームを重複登録しない。
games = [
  {
    slug: "midori-fairway",
    title: "みどりのフェアウェイ",
    genre: "運営",
    released_on: Date.iso8601("2021-05-28"),
    cover_image: "games/midori-fairway.jpg",
    synopsis: "閉鎖寸前の丘陵コースを引き継ぎ、芝を整え、コースを改修し、季節や客層に合わせて料金と大会を企画する。かつて地元の名物だったオープン大会を復活させよう。"
  },
  {
    slug: "sakamichi-kissa",
    title: "坂道喫茶 ひとやすみ",
    genre: "運営",
    released_on: Date.iso8601("2022-10-14"),
    cover_image: "games/sakamichi-kissa.jpg",
    synopsis: "坂の途中にある小さな喫茶店を引き継ぐ。豆の仕入れや一日のメニューを決め、常連客の好みを覚えながら、店を街の人がひと息つける場所に育てていく。"
  },
  {
    slug: "shiokaze-city",
    title: "潮風市計画",
    genre: "運営",
    released_on: Date.iso8601("2023-07-21"),
    cover_image: "games/shiokaze-city.jpg",
    synopsis: "海辺の小さな港町から街づくりを始める。住宅、産業、公共交通を整え、港の発展と海岸の保全の折り合いをつけながら、住民が暮らし続けられる都市をつくる。"
  },
  {
    slug: "namima-frontier",
    title: "波間の開拓記",
    genre: "運営",
    released_on: Date.iso8601("2024-08-09"),
    cover_image: "games/namima-frontier.jpg",
    synopsis: "地図にも載っていない無人島に、少人数の開拓隊が上陸する。水と食料を確保し、畑や船着き場を整え、嵐の季節を越えられる集落を築く。島を調べるほど、残された古い道具の謎が深まっていく。"
  },
  {
    slug: "em-eirthmoon",
    title: "EM -EirthMoon-",
    genre: "SF",
    released_on: Date.iso8601("2025-11-14"),
    cover_image: "games/em-eirthmoon.jpg",
    synopsis: "月面都市が地球に宣戦布告し、両者を結ぶ定期航路が途絶える。連絡船の航法士となったあなたは、地球からの避難要請と、月から届いた停戦を求める通信を受け取る。戦争が始まった理由を探りながら、両側の市民が生き延びられる道を選ぶSFアドベンチャー。"
  }
]

Game.transaction do
  games.each do |attributes|
    game = Game.find_or_initialize_by(slug: attributes.fetch(:slug))
    game.assign_attributes(attributes.except(:slug))
    game.save! if game.changed?
  end
end
