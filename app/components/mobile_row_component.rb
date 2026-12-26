# frozen_string_literal: true

# Ligne d'une liste mobile de l'admin, là où le tableau complet ne tient pas :
# un titre, un sous-titre et quelques repères, sur toute la largeur cliquable.
#
#   render MobileRowComponent.new(href: admin_user_path(user), title: user.full_name,
#                                 subtitle: user.email, meta: [ "Licence payée" ])
class MobileRowComponent < ApplicationComponent
  def initialize(href:, title:, subtitle: nil, meta: [])
    @href = href
    @title = title
    @subtitle = subtitle
    @meta = meta.compact_blank
  end

  private

  attr_reader :href, :title, :subtitle, :meta
end
