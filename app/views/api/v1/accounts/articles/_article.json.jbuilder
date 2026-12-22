json.id article.id
json.slug article.slug
json.title article.title
json.content article.content
json.description article.description
json.status article.status
json.draft_title article.draft_title
json.draft_content article.draft_content
json.position article.position
json.locale article.public_locale
json.associated_article_id article.associated_article_id
json.account_id article.account_id
json.created_at article.created_at.to_i
json.updated_at article.updated_at.to_i
json.meta article.meta
json.locale article.public_locale
json.associated_article_id article.associated_article_id

if article.root_article.present?
  json.root_article do
    json.id article.root_article.id
    json.title article.root_article.title
    json.locale article.root_article.public_locale
  end
else
  json.root_article nil
end

json.category do
  json.id article.category_id
  json.name article.category&.name
  json.slug article.category&.slug
  json.locale article.category&.locale
  json.icon article.category&.icon
  json.icon_color article.category&.icon_color
end

json.views article.views

json.slug_redirects do
  json.array! article.slug_redirects.order(:created_at) do |redirect|
    json.id redirect.id
    json.slug redirect.slug
    json.created_at redirect.created_at.to_i
  end
end

if article.author&.current_account_user
  json.author do
    json.partial! 'api/v1/models/agent', formats: [:json], resource: article.author
  end
end

json.associated_articles do
  # The whole translation family (root and siblings), not only the articles
  # pointing at this one, so a translation knows every locale already taken.
  family = article.translation_family.where.not(id: article.id)
  if family.any?
    json.array! family.each do |associated_article|
      json.partial! 'api/v1/accounts/articles/associated_article', formats: [:json], article: associated_article
    end
  end
end
