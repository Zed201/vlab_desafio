class ApplicationPolicy
  attr_reader :user, :record
  # 0 = public
  # 1 = logged_in
  # 2 = admin_only
  VISIBILITY_MAP = {
    0 => :public,
    1 => :logged_in,
    2 => :admin_only
  }.freeze

  def initialize(user, record)
    @user = user
    @record = record
  end

  def check_visibility
    case VISIBILITY_MAP[record.visibility]
    when :public
      true
    when :logged_in
      user.present?
    when :admin_only
      user&.admin?
    else
      false
    end
  end
  # a base de indexar e ver vai depender da visibilidade
  def index?
    check_visibility
  end

  def show?
    check_visibility
  end
  
  def create?
    user.present? # Tem que estar logado
  end

  def update?
    # TODO: TESTAR ISSO, se apenas quem criou pode mudar, destruir...
    # pode fazer update tanto o admin ou o criador
    return false unless user
    user.admin? || record.user_creator_id == user.id
  end

  def destroy?
    # pode fazer update tanto o admin ou o criador
    return false unless user
    user.admin? || record.user_creator_id == user.id
  end

  def new?
    create?
  end

  def edit?
    update?
  end

  class Scope
    attr_reader :user, :scope

    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      scope.visible_to(user)
    end
  end
end
