# frozen_string_literal: true

# Safely adds lazy loading and async decoding to <img> tags that don't already
# declare a loading attribute (handles multiline <img> tags so loading="eager" is respected).
Jekyll::Hooks.register [:posts, :pages], :post_render do |doc|
  next unless doc.output_ext == ".html"

  doc.output.gsub!(/<img\b[^>]*>/im) do |tag|
    updated = tag
    unless updated =~ /\bloading\s*=/i
      updated = updated.sub(/\A<img\b/i, '<img loading="lazy"')
    end
    unless updated =~ /\bdecoding\s*=/i
      updated = updated.sub(/\A<img\b/i, '<img decoding="async"')
    end
    updated
  end
end
