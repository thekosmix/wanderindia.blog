# Runs in :site, :pre_render — AFTER all generators (including jekyll-paginate & jekyll-archives)
# and BEFORE Liquid renders HTML pages and sitemap.xml.
# 1. Excludes paginated homepages (/page2/+) from sitemap.xml.
# 2. Populates unique meta descriptions on State, Zone, Category, and Year archive pages.
module WanderIndia
  ZONES = [
    "North India",
    "North-East India",
    "South India",
    "West India",
    "Central India",
    "East India"
  ].freeze

  Jekyll::Hooks.register :site, :pre_render do |site|
    site.pages.each do |page|
      if page.url =~ %r{\A/page\d+/}
        page.data["sitemap"] = false
      end

      next unless page.data["layout"] == "archive"

      title = (page.respond_to?(:title) ? page.title : page.data["title"]).to_s
      type = (page.respond_to?(:type) ? page.type : page.data["type"]).to_s
      date_val = page.respond_to?(:date) ? page.date : page.data["date"]

      desc =
        if type == "tag" && ZONES.include?(title)
          site.data.dig("zones", title, "description")
        elsif type == "tag"
          site.data.dig("states", title, "intro")
        elsif type == "category"
          site.data.dig("categories", title, "description")
        elsif type == "year" && date_val
          year = date_val.respond_to?(:strftime) ? date_val.strftime("%Y") : date_val.to_s[0, 4]
          "First-hand India travel guides, city itineraries, and unaltered photos from trips taken in #{year} on Wander India."
        end

      if desc && !desc.to_s.strip.empty?
        page.data["description"] = desc.to_s.strip
      end
    end
  end
end
