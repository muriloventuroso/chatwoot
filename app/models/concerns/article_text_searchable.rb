module ArticleTextSearchable
  extend ActiveSupport::Concern

  included do
    # The search tsvector is as large as the content itself and only text_search reads it, in SQL.
    self.ignored_columns += ['search_vector']

    # - search_vector is a stored generated column (GIN indexed, see AddSearchVectorToArticles) that already holds the
    #   unaccented title/description/content weighted A/B/C, so `against` only names the source columns.
    #   Changing the weights or columns means changing that column. See: https://github.com/Casecommons/pg_search#weighting
    # - the normalization is for ensuring the long articles that mention the search term too many times are not ranked higher.
    #   it divides rank by log(document_length) to prevent longer articles from ranking higher just due to size.
    #   See: https://github.com/Casecommons/pg_search#normalization
    # - ignoring accents unaccents the query so "configuracao" matches "configuração", like the column does
    pg_search_scope(
      :text_search,
      against: %i[title description content],
      using: {
        tsearch: {
          prefix: true,
          normalization: 2,
          tsvector_column: 'search_vector'
        }
      },
      ignoring: :accents,
      ranked_by: ':tsearch'
    )
  end
end
