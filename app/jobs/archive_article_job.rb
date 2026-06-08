class ArchiveArticleJob < ApplicationJob
  queue_as :default

  def perform(*args)
    article.update(archived: true)
  end
end
