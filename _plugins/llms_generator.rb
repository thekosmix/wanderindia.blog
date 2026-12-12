# Generates /llms.txt (curated structured directory) and /llms-full.txt (clean plain-text
# Markdown corpus of all guides, quick facts, itineraries, and FAQs) automatically on every build.
module WanderIndia
  class LlmsGenerator < Jekyll::Generator
    safe true
    priority :low

    ZONE_ORDER = [
      "North India",
      "South India",
      "North-East India",
      "West India",
      "Central India",
      "East India"
    ].freeze

    def generate(site)
      base_url = site.config["url"].to_s.chomp("/")
      posts = site.posts.docs.sort_by { |p| p.date }.reverse

      llms_txt = build_llms_txt(site, posts, base_url)
      llms_full_txt = build_llms_full_txt(site, posts, base_url)

      write_virtual_page(site, "llms.txt", llms_txt)
      write_virtual_page(site, "llms-full.txt", llms_full_txt)
    end

    private

    def write_virtual_page(site, filename, content)
      page = Jekyll::PageWithoutAFile.new(site, site.source, "", filename)
      page.content = content
      page.data["layout"] = nil
      page.data["sitemap"] = false
      site.pages << page
    end

    def slugify(str)
      Jekyll::Utils.slugify(str.to_s)
    end

    def zone_for_post(post, zones_data)
      tags = Array(post.data["tags"])
      ZONE_ORDER.each do |z|
        return z if tags.include?(z)
        states = Array(zones_data.dig(z, "states"))
        return z if (tags & states).any?
      end
      "International"
    end

    def state_for_post(post)
      qf_state = post.data.dig("quick_facts", "state")
      return qf_state.to_s.strip unless qf_state.to_s.strip.empty?

      tags = Array(post.data["tags"]).reject { |t| ZONE_ORDER.include?(t) }
      return tags.first.to_s.strip unless tags.empty?

      "General"
    end

    def clean_markdown(raw)
      text = raw.to_s.dup
      # Strip publicalbum carousel widget HTML blocks completely
      text.gsub!(%r{<div[^>]*class=["'][^"']*pa-carousel-widget[^"']*["'][^>]*>.*?</div>}mi, "")
      # Strip HTML comments, scripts, styles, iframes
      text.gsub!(/<!--.*?-->/m, "")
      text.gsub!(%r{<(script|style|iframe)\b[^>]*>.*?</\1>}mi, "")
      # Convert HTML links <a href="url">label</a> -> [label](url)
      text.gsub!(%r{<a\s+[^>]*href=["']([^"']+)["'][^>]*>(.*?)</a>}mi) { "[#{$2.gsub(/<[^>]+>/, '').strip}](#{$1})" }
      # Strip any remaining HTML tags
      text.gsub!(/<[^>]+>/, "")
      # Decode common HTML entities
      text.gsub!("&amp;", "&")
      text.gsub!("&nbsp;", " ")
      text.gsub!("&mdash;", "—")
      text.gsub!("&ndash;", "–")
      text.gsub!("&rarr;", "->")
      text.gsub!("&larr;", "<-")
      # Collapse excessive blank lines
      text.gsub!(/\r\n?/, "\n")
      text.gsub!(/\n{3,}/, "\n\n")
      text.strip
    end

    def quick_facts_inline(post)
      qf = post.data["quick_facts"]
      return "" unless qf.is_a?(Hash) && !qf.empty?

      parts = []
      parts << "Best time: #{qf['best_time']}" if qf["best_time"]
      parts << "Duration: #{qf['duration']}" if qf["duration"]
      parts << "Airport: #{qf['airport']}" if qf["airport"]
      parts << "Railway: #{qf['railway']}" if qf["railway"]
      parts.empty? ? "" : " (#{parts.join(' | ')})"
    end

    def build_llms_txt(site, posts, base_url)
      zones_data = site.data["zones"] || {}
      categories_data = site.data["categories"] || {}

      planning_posts = posts.select { |p| p.url.include?("trip-planning-") }
      destination_posts = posts.reject { |p| p.url.include?("trip-planning-") }

      grouped = Hash.new { |h, k| h[k] = Hash.new { |h2, k2| h2[k2] = [] } }
      destination_posts.each do |post|
        zone = zone_for_post(post, zones_data)
        state = state_for_post(post)
        grouped[zone][state] << post
      end

      lines = []
      lines << "# Wander India"
      lines << ""
      lines << "> Wander India (#{base_url}) is a first-hand India travel blog by Siddharth Kumar — Level-9 Google Local Guide (46M+ views) who has explored 30 of 36 Indian states and union territories. Every guide features practical how-to-reach logistics, day-by-day city itineraries, quick travel facts, traveler FAQs, and unaltered phone photography."
      lines << ""
      lines << "- Author: Siddharth Kumar (#{base_url}/about/)"
      lines << "- Total Guides: #{posts.size} (#{destination_posts.size} destination guides + #{planning_posts.size} trip-planning guides)"
      lines << "- Full Plain-Text Corpus: #{base_url}/llms-full.txt"
      lines << "- XML Sitemap: #{base_url}/sitemap.xml"
      lines << "- RSS Feed: #{base_url}/feed.xml"
      lines << ""
      lines << "## Core Navigation & Hubs"
      lines << ""
      lines << "- [Home — Wander India Travel Guides](#{base_url}/): Latest destination guides and trip-planning hubs across India."
      lines << "- [About Siddharth Kumar & Wander India](#{base_url}/about/): Author credentials, unaltered photography standards, Google Local Guide stats, and India travel map."
      lines << "- [Explore by Indian State & UT](#{base_url}/states/): Directory of 30+ Indian states and union territories with geography, culture, cuisine, and destination guides."
      lines << "- [Explore by Indian Zone](#{base_url}/zones/): Regional hubs covering North, South, North-East, West, Central, and East India."
      lines << "- [Explore by Travel Category](#{base_url}/trips-and-travel-categories/): 26 curated travel themes including Hill Stations, Beaches, Trekking, Wildlife & Safari, Waterfalls, Monuments & Forts, and Pilgrimage."
      lines << "- [Trips Yearbook](#{base_url}/trips-yearbook/): Chronological archive of trips taken from 2011 to present."
      lines << "- [Full Plain-Text Travel Guide Corpus](#{base_url}/llms-full.txt): Complete plain-text/Markdown text of all #{posts.size} guides, itineraries, quick facts, and FAQs."
      lines << ""

      unless planning_posts.empty?
        lines << "## Regional Trip Planning Guides & Operator Reviews"
        lines << ""
        planning_posts.each do |post|
          desc = post.data["description"].to_s.strip
          lines << "- [#{post.data['title']}](#{base_url}#{post.url}): #{desc}"
        end
        lines << ""
      end

      lines << "## Destination Guides by Indian Zone & State"
      lines << ""
      (ZONE_ORDER + ["International"]).each do |zone|
        next unless grouped.key?(zone) && !grouped[zone].empty?

        if ZONE_ORDER.include?(zone)
          zone_url = "#{base_url}/places-to-visit-in-#{slugify(zone)}/"
          zone_snippet = zones_data.dig(zone, "snippet").to_s.strip
          lines << "### [#{zone}](#{zone_url})"
          lines << "#{zone_snippet}" unless zone_snippet.empty?
        else
          lines << "### International Destinations"
        end
        lines << ""

        grouped[zone].keys.sort.each do |state|
          state_posts = grouped[zone][state].sort_by { |p| p.data["title"].to_s }
          if ZONE_ORDER.include?(zone) && state != "General"
            lines << "#### #{state} (#{base_url}/places-to-visit-in-#{slugify(state)}/)"
          else
            lines << "#### #{state}"
          end
          state_posts.each do |post|
            desc = post.data["description"].to_s.strip
            qf_str = quick_facts_inline(post)
            lines << "- [#{post.data['title']}](#{base_url}#{post.url}): #{desc}#{qf_str}"
          end
          lines << ""
        end
      end

      unless categories_data.empty?
        lines << "## Travel Categories"
        lines << ""
        categories_data.keys.sort.each do |cat|
          desc = categories_data.dig(cat, "description").to_s.strip
          lines << "- [#{cat}](#{base_url}/trips-and-travel-categories/#{slugify(cat)}/): #{desc}"
        end
        lines << ""
      end

      lines.join("\n")
    end

    def build_llms_full_txt(site, posts, base_url)
      zones_data = site.data["zones"] || {}
      lines = []
      lines << "# Wander India — Complete Travel Guide Corpus"
      lines << ""
      lines << "Website: #{base_url}/"
      lines << "Author: Siddharth Kumar (Level-9 Google Local Guide, 46M+ views, 30 Indian states & UTs explored) — #{base_url}/about/"
      lines << "Summary Index: #{base_url}/llms.txt"
      lines << "Total Guides: #{posts.size}"
      lines << ""
      lines << "All guides below are first-hand travel reports written by Siddharth Kumar for Wander India (wanderindia.blog), including transport routes, day-by-day itineraries, quick travel facts, and traveler FAQs."
      lines << ""
      lines << "---"
      lines << ""

      ordered_posts = posts.sort_by do |p|
        is_planning = p.url.include?("trip-planning-") ? 0 : 1
        zone_idx = ZONE_ORDER.index(zone_for_post(p, zones_data)) || 99
        [is_planning, zone_idx, state_for_post(p), p.data["title"].to_s]
      end

      ordered_posts.each do |post|
        title = post.data["title"].to_s.strip
        url = "#{base_url}#{post.url}"
        pub = post.date.strftime("%Y-%m-%d")
        mod = post.data["last_modified_at"] ? post.data["last_modified_at"].to_s[0, 10] : pub
        desc = post.data["description"].to_s.strip
        cats = Array(post.data["categories"]).join(", ")
        tags = Array(post.data["tags"]).join(", ")
        rating = post.data["rating"]
        qf = post.data["quick_facts"]
        faqs = Array(post.data["faq"])

        lines << "## #{title}"
        lines << ""
        lines << "- URL: #{url}"
        lines << "- Published: #{pub} | Last Updated: #{mod}"
        lines << "- Region/Tags: #{tags}" unless tags.empty?
        lines << "- Categories: #{cats}" unless cats.empty?
        lines << "- Traveler Rating: #{rating}/5" if rating
        lines << "- Summary: #{desc}" unless desc.empty?

        if qf.is_a?(Hash) && !qf.empty?
          lines << ""
          lines << "### Quick Travel Facts"
          lines << "- State: #{qf['state']}" if qf["state"]
          lines << "- Best Time to Visit: #{qf['best_time']}" if qf["best_time"]
          lines << "- Ideal Duration: #{qf['duration']}" if qf["duration"]
          lines << "- Nearest Airport: #{qf['airport']}" if qf["airport"]
          lines << "- Nearest Railway Station: #{qf['railway']}" if qf["railway"]
        end

        body = clean_markdown(post.content)
        unless body.empty?
          lines << ""
          lines << body
        end

        unless faqs.empty?
          lines << ""
          lines << "### Frequently Asked Questions"
          faqs.each do |item|
            q = item["question"].to_s.strip
            a = item["answer"].to_s.strip
            next if q.empty? || a.empty?
            lines << "- Q: #{q}"
            lines << "  A: #{a}"
          end
        end

        lines << ""
        lines << "---"
        lines << ""
      end

      lines.join("\n")
    end
  end
end
