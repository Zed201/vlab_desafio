# app/models/author.rb
class Author < ApplicationRecord
  has_many :materials, dependent: :restrict_with_error
  
  
  enum :author_type, { person: 0, institution: 1 }
  validates :author_type, presence: true 
  
  validates :name, length: { in: 3..80 }
  validate :person_birth_date_present
  validate :institution_city_present
  validate :birth_date_not_in_future
  
  private
  
  def person_birth_date_present
    if author_type == :person && birth_date.blank?
      errors.add(:birth_date, "must be present for person type")
    end
  end
  
  def institution_city_present
    if author_type == :institution && city.blank?
      errors.add(:city, "must be present for institution type")
    end
  end
  
  def birth_date_not_in_future
    if birth_date.present? && birth_date > Date.current
      errors.add(:birth_date, "cannot be in the future")
    end
  end
end