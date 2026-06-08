class Article < ApplicationRecord

  def archive_article
    self.archived = true if reports_count >= 3
  end

  before_save :archive_article
  belongs_to :user
  has_one_attached :image

  scope :active, -> { where(archived: false) }

  scope :archived_articles, -> {
    where(archived: true)
  }

  scope :reported, -> {
    where("reports_count > 0")
  }

end
