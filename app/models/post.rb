class Post < ApplicationRecord
  STATUSES = %w[draft published].freeze
  FEATURED_IMAGE_TYPES = %w[image/jpeg image/png image/webp image/gif].freeze
  MAX_FEATURED_IMAGE_SIZE = 5.megabytes

  belongs_to :user
  belongs_to :category, optional: true
  has_many :comments, dependent: :destroy
  has_one_attached :featured_image

  before_validation :set_slug
  before_validation :set_published_at, if: :published?
  validate :featured_image_is_supported

  validates :title, presence: true, length: { maximum: 255 }
  validates :content, presence: true
  validates :slug, presence: true, uniqueness: true,
                   format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :status, inclusion: { in: STATUSES }
  validates :excerpt, length: { maximum: 500 }
  validates :category, presence: true, if: -> { category_id.present? }

  scope :published, -> { where(status: "published").where.not(published_at: nil) }
  scope :latest, -> { order(published_at: :desc, created_at: :desc) }

  def published?
    status == "published"
  end

  def to_param
    slug
  end

  private

  def featured_image_is_supported
    return unless featured_image.attached?

    unless FEATURED_IMAGE_TYPES.include?(featured_image.blob.content_type)
      errors.add(:featured_image, "must be a JPEG, PNG, WebP, or GIF image")
    end
    if featured_image.blob.byte_size > MAX_FEATURED_IMAGE_SIZE
      errors.add(:featured_image, "must be smaller than 5 MB")
    end
  end

  def set_slug
    return if title.blank? || (persisted? && !will_save_change_to_title? && slug.present?)

    base_slug = title.parameterize.presence || "post"
    candidate = base_slug
    suffix = 2
    while self.class.where.not(id: id).exists?(slug: candidate)
      candidate = "#{base_slug}-#{suffix}"
      suffix += 1
    end
    self.slug = candidate
  end

  def set_published_at
    self.published_at ||= Time.current
  end
end