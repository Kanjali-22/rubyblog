class Category < ApplicationRecord
  has_many :posts, dependent: :restrict_with_error

  normalizes :name, with: ->(name) { name.strip }

  before_validation :set_slug

  validates :name, presence: true, length: { maximum: 100 }, uniqueness: { case_sensitive: false }
  validates :slug, presence: true, uniqueness: { case_sensitive: false },
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :description, length: { maximum: 2_000 }

  def to_param
    slug
  end

  private

  def set_slug
    return if name.blank? || (persisted? && !will_save_change_to_name? && slug.present?)

    base_slug = name.parameterize.presence || "category"
    candidate = base_slug
    suffix = 2
    while self.class.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base_slug}-#{suffix}"
      suffix += 1
    end
    self.slug = candidate
  end
end