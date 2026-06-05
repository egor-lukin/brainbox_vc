module ApplicationHelper
  def markdown(text)
    renderer = Redcarpet::Render::HTML.new(hard_wrap: true, filter_html: false)
    md = Redcarpet::Markdown.new(renderer, autolink: true, tables: true, fenced_code_blocks: true, strikethrough: true)
    sanitize(md.render(text.to_s), tags: %w[p br strong em ul ol li code pre blockquote a h1 h2 h3 h4 h5 h6 table thead tbody tr th td del], attributes: %w[href])
  end
end
