class PacksController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :buy ]

  def index
    # Connecté : CanCanCan filtre selon les permissions
    # Non connecté : uniquement les packs marqués "public" par l’admin
    packs = Pack.active.ordered.select { |pack| user_signed_in? ? can?(:read, pack) : pack.public? }
    @credits_packs, @licence_packs, @stage_packs, @inscription_tournoi_packs, @equipements_packs =
      %w[credits licence stage inscription_tournoi equipements].map { |type| packs.select { |pack| pack.pack_type == type } }

    # Bienvenue tant que la licence n'est pas payée ; ensuite DossierPendingComponent prend le relais.
    @show_activation_notice = user_signed_in? && !current_user.licence_payee?
    @current_balance = current_user&.balance&.amount || 0
    @resume_session = resume_session
    return unless @resume_session

    @missing = Sessions::CtaState.new(session: @resume_session, user: current_user).missing_credits
    return unless @missing.positive?

    @suggestion = @credits_packs.select { |pack| pack.credits >= @missing }.min_by { |pack| [ pack.credits, pack.amount_cents ] }
    @credits_packs.unshift(@credits_packs.delete(@suggestion)) if @suggestion
  end

  def buy
    @pack = Pack.find(params[:id])
    return redirect_to(packs_path, alert: "Ce pack n'est plus disponible") unless @pack.active?

    # Vérification des permissions CanCanCan ; hors connexion, seuls les packs
    # "public" sont achetables.
    if user_signed_in?
      authorize! :buy, @pack
    elsif !@pack.public?
      return redirect_to(new_user_session_path, alert: "Connecte-toi pour acheter ce pack.")
    end

    tournament = @pack.tournament
    if tournament&.paid_by?(current_user)
      return redirect_to(tournament_path(tournament), notice: "Tu as déjà réglé ce tournoi.")
    end

    buyer = user_signed_in? ? current_user : ensure_guest_user!
    return if performed? # ensure_guest_user! peut render/redirect

    # Page de transition aux couleurs du club, qui poste vers Sherlock's.
    @credit_purchase, @payment_request = CreditPurchases::Start.new(user: buyer, pack: @pack).call
    if @pack.pack_type_credits? && (match = resume_session)
      # Le POST bancaire est externe. La session sera relue sur le GET du reçu.
      session[:reservation_return] = {
        purchase_id: @credit_purchase.id, session_id: match.id, filters: Sessions::ReturnParams.from(params)
      }
    end
    render :redirect
  rescue StandardError => e
    Rails.logger.error("Payment creation failed: #{e.message}")
    redirect_to packs_path, alert: "Erreur lors de la création du paiement: #{e.message}"
  end

  # CanCanCan gère les permissions via app/models/ability.rb
  private

  def resume_session
    return unless can?(:read, Session) && params[:resume_session].to_s.match?(/\A[0-9]+\z/)

    Session.held.upcoming.find_by(id: params[:resume_session])
  end

  def ensure_guest_user!
    if params[:guest].blank?
      render :guest_info, status: :ok
      return
    end

    result = Users::GuestSignup.new(**guest_identity_params.to_h.symbolize_keys).call
    return result.user if result.user

    flash.now[:alert] = result.error
    render :guest_info, status: :unprocessable_entity
  end

  def guest_identity_params
    params.require(:guest).permit(:email, :first_name, :last_name)
  end
end
