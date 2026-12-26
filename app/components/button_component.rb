# frozen_string_literal: true

# Bouton standard de l'app.
#
#   render ButtonComponent.new(href: packs_path) { "Voir les packs" }      # lien
#   render ButtonComponent.new(type: "submit", full_width: true) { "OK" }  # bouton
#   render ButtonComponent.new(href: buy_pack_path(pack), method: :post,  # formulaire
#                              data: { turbo: false }) { "Acheter" }
#
# Avec `method` autre que :get, le bouton est rendu par `button_to` : un
# formulaire qui envoie la requête, comme les boutons d'achat le faisaient.
class ButtonComponent < ApplicationComponent
  attr_reader :variant, :size, :options

  def initialize(variant: :primary, size: :medium, shape: :square, icon_only: false, full_width: false, **options)
    @variant = variant
    @size = size
    @shape = shape
    @icon_only = icon_only
    @full_width = full_width
    @options = options
  end

  def tag_name
    options[:href] || options[:url] ? :a : :button
  end

  def form?
    options[:method].present? && options[:method].to_sym != :get
  end

  def url
    options[:href] || options[:url]
  end

  def icon_path
    case options[:icon]
    when :plus
      "M12 4v16m8-8H4"
    when :edit
      "M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"
    when :delete
      "M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"
    when :save
      "M8 7H5a2 2 0 00-2 2v9a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-3m-1 4l-3 3m0 0l-3-3m3 3V4"
    when :cancel
      "M6 18L18 6M6 6l12 12"
    when :arrow_left
      "M10 19l-7-7m0 0l7-7m-7 7h18"
    when :arrow_right
      "M14 5l7 7m0 0l-7 7m7-7H3"
    end
  end

  def icon_svg
    return unless options[:icon]

    tag.svg(class: "w-4 h-4", fill: "none", stroke: "currentColor", viewBox: "0 0 24 24") do
      tag.path("stroke-linecap" => "round", "stroke-linejoin" => "round", "stroke-width" => "2", d: icon_path)
    end
  end

  def classes
    base = "inline-flex items-center justify-center gap-2 font-semibold focus:outline-none focus:ring-2 focus:ring-offset-2 transition-colors duration-150 disabled:opacity-50 disabled:cursor-not-allowed"
    [ base, shape_classes, variant_classes, size_classes, ("w-full" if @full_width), options[:class] ].compact.join(" ")
  end

  private

  attr_reader :shape, :icon_only

  def variant_classes
    case variant
    when :primary
      "bg-brand hover:bg-brand-dark text-white focus:ring-brand"
    when :dark
      "bg-gray-900 hover:bg-gray-700 text-white focus:ring-gray-900"
    when :secondary
      "bg-white border border-gray-300 text-gray-900 hover:border-gray-900 focus:ring-gray-900"
    when :ghost
      "bg-transparent border border-transparent text-gray-900 hover:bg-gray-100 focus:ring-gray-400"
    when :filter
      # Un seul état visuel et accessible pour chaque filtre : sélectionné = encre.
      "min-h-11 bg-transparent border border-transparent text-gray-900 hover:bg-gray-100 " \
        "aria-[current=true]:bg-gray-900 aria-[current=true]:border-gray-900 aria-[current=true]:text-white " \
        "aria-[current=true]:hover:bg-gray-800 focus:ring-gray-900"
    when :link, :tertiary
      "bg-transparent border border-transparent text-gray-900 underline decoration-gray-400 underline-offset-4 hover:decoration-gray-900 focus:ring-gray-900"
    when :destructive, :danger
      "bg-red-600 hover:bg-red-700 text-white focus:ring-red-600"
    when :success
      "bg-green-600 hover:bg-green-700 text-white focus:ring-green-600"
    when :warning
      "bg-orange-600 hover:bg-orange-700 text-white focus:ring-orange-600"
    when :info
      "bg-blue-700 hover:bg-blue-800 text-white focus:ring-blue-700"
    else
      "bg-gray-600 hover:bg-gray-700 text-white focus:ring-gray-500"
    end
  end

  def shape_classes
    case shape
    when :square
      "rounded-none"
    when :pill
      "rounded-full"
    else
      "rounded-none"
    end
  end

  def size_classes
    case size
    when :small
      icon_only ? "h-9 w-9 text-sm" : "px-3 py-2 text-sm"
    when :medium
      icon_only ? "h-11 w-11 text-sm" : "min-h-11 px-4 py-2 text-sm"
    when :large
      icon_only ? "h-11 w-11 text-base" : "px-5 py-3 text-base"
    when :xl
      icon_only ? "h-12 w-12 text-lg" : "px-6 py-4 text-lg"
    else
      icon_only ? "h-11 w-11 text-sm" : "min-h-11 px-4 py-2 text-sm"
    end
  end
end
