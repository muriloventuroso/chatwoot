# Markdown has no image size or alignment, so the article editor (and articles imported from
# another help center) carry them as cw_image_width and cw_image_align on the URL. This turns
# both into the inline style the rendered article gets.
module PortalArticleImageStyle
  ALIGNS = {
    'center' => 'display: block; margin-left: auto; margin-right: auto;',
    'right' => 'display: block; margin-left: auto;'
  }.freeze

  private

  def image_style(src)
    width = extract_image_width(src)
    styles = []
    styles << "width: #{width}; max-width: 100%; height: auto;" if width
    styles << ALIGNS[query_param(src, 'cw_image_align')]
    styles.compact.join(' ').presence
  end

  def extract_image_width(src)
    extract_px_param(src, 'cw_image_width')
  end

  def query_param(src, key)
    query = URI.parse(src).query
    query && CGI.parse(query)[key]&.first
  rescue URI::InvalidURIError
    nil
  end

  def extract_px_param(src, key)
    return unless query_param(src, key) =~ /\A(\d+)px\z/

    px = Regexp.last_match(1).to_i
    "#{px}px" if px.between?(1, 2000)
  end
end
