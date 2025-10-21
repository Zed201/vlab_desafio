class MaterialPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(usuario_criador_id: user.id)
      end
    end
  end

  def show?
    true
  end

  def create?
    user.present?
  end

  def update?
    user.admin? || record.usuario_criador_id == user.id
  end

  def destroy?
    user.admin? || record.usuario_criador_id == user.id
  end
end
