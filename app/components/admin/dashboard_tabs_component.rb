# frozen_string_literal: true

module Admin
  class DashboardTabsComponent < ApplicationComponent
    def initialize(active_tab: "overview")
      @active_tab = active_tab
    end

    private

    attr_reader :active_tab

    def tabs
      [
        { id: "overview", name: "Accueil", icon: "layout-dashboard" },
        { id: "attendance", name: "Fréquentation", icon: "users" },
        { id: "revenue", name: "Revenus", icon: "euro" },
        { id: "coaches", name: "Coachs", icon: "dumbbell" },
        { id: "alerts", name: "Alertes", icon: "triangle-alert" }
      ]
    end

    def tab_classes(tab_id)
      base_classes = "inline-flex items-center min-h-11 whitespace-nowrap px-2 sm:px-4 py-2 text-sm font-medium rounded-none transition-colors duration-200"

      if tab_id == active_tab
        "#{base_classes} bg-brand text-white"
      else
        "#{base_classes} text-gray-500 hover:text-gray-700 hover:bg-gray-100"
      end
    end
  end
end
