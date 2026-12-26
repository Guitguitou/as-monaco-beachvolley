class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern unless Rails.env.test?
  before_action :authenticate_user!, except: :accueil
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :redirect_non_activated_users

  def accueil
    # Redirect authenticated non-activated users to packs
    if user_signed_in? && Users::ActivationGate.restricted?(current_user)
      redirect_to packs_path
      return
    end

    @next_stage = Stage.ordered_for_players.find { |stage| stage.current_or_upcoming? }
    @members_count = User.count
    @terrains_count = Terrain.active.count
    @sessions_per_month = Session.held.in_current_month.count

    render layout: "home"
  end

  protected

  def after_sign_in_path_for(resource)
    # Connexion demandée par Claude pendant l'autorisation OAuth du connecteur
    # MCP : on reprend l'autorisation là où elle s'était arrêtée.
    stored = stored_location_for(resource)
    return stored if stored&.start_with?("/oauth/")

    return packs_path if Users::ActivationGate.restricted?(resource)
    return admin_root_path if resource.financial_manager? && !resource.admin?

    # Reprendre uniquement les écrans de consultation du club.
    return stored if stored&.match?(%r{\A/(sessions|annonces|stages|tournois|me/sessions|equipements|profile|performances)(/\d+)?(\?|\z)})

    home_path
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :first_name, :last_name ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :first_name, :last_name ])
  end

  private

  # Ajoute des messages à l'alerte déjà en flash au lieu de l'écraser.
  def append_flash_alert(messages)
    flash[:alert] = [ flash[:alert], *messages ].compact_blank.join("; ") if messages.any?
  end

  # Redirect non-activated users to limited pages
  def redirect_non_activated_users
    return unless user_signed_in? && Users::ActivationGate.restricted?(current_user)
    return if Users::ActivationGate.allows?(request.path)

    alert = if current_user.licence_payee?
      "Ton dossier n'est pas encore complet : le club doit le valider avant que tu puisses t'inscrire aux sessions."
    else
      "Ton compte n'est pas encore activé. Le club doit valider ta licence et ton dossier avant les entraînements."
    end
    redirect_to packs_path, alert:
  end
end
