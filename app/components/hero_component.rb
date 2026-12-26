# frozen_string_literal: true

class HeroComponent < ApplicationComponent
  renders_one :top
  renders_one :eyebrow
  renders_one :meta
  renders_one :actions

  WRAPPERS = {
    red: "bg-brand",
    white: "bg-white border-b border-gray-200"
  }.freeze

  def initialize(title:, subtitle: nil, variant: :red, flush_title: false)
    @title = title
    @subtitle = subtitle
    @variant = variant
    @flush_title = flush_title
  end

  private

  attr_reader :title, :subtitle, :variant, :flush_title

  def wrapper_classes
    WRAPPERS.fetch(variant.to_sym, "bg-gray-900")
  end

  def title_classes
    base = "text-3xl sm:text-4xl lg:text-5xl font-display tracking-tight leading-tight #{light? ? 'text-gray-900' : 'text-white'}"
    flush_title ? base : "mt-3 #{base}"
  end

  def subtitle_classes
    "mt-2 text-sm #{light? ? 'text-gray-600' : 'text-white'}"
  end

  def light?
    variant.to_sym == :white
  end
end
