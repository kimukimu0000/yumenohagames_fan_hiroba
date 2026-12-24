# DBを扱うモデルの共通基底。UserやPostなどがこのクラスを継承する。
class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
end
