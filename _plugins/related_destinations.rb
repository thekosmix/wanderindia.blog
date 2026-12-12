# Precomputes two strictly deduplicated Related Destinations buckets on every destination post:
#   1. Geographic ("More Destinations in <State>" or "<State> & <Zone>") — up to 3 posts
#   2. Thematic ("Similar <Category> Getaways Across India") — up to 3 posts from OTHER states
# Also attaches the Zone's regional trip-planning guide CTA when available.
module WanderIndia
  class RelatedDestinationsGenerator < Jekyll::Generator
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
      zones_data = site.data["zones"] || {}
      dest_posts = site.posts.docs.select { |p| destination_post?(p) }

      # Precompute metadata per destination post for fast O(N^2) scoring
      meta = {}
      dest_posts.each do |p|
        meta[p.url] = {
          state: state_for(p),
          zone: zone_for(p, zones_data),
          cats: Array(p.data["categories"]).map(&:to_s),
          rating: (p.data["rating"] || 0).to_f,
          date: p.date.to_i
        }
      end

      dest_posts.each do |post|
        m = meta[post.url]
        state = m[:state]
        zone = m[:zone]
        cats = m[:cats]
        used = { post.url => true }

        # Bucket 1: Same State first, then backfill from Same Zone (never claim another state is in `state`)
        same_state = dest_posts.select do |other|
          !used[other.url] && !state.empty? && meta[other.url][:state] == state
        end.sort_by do |other|
          om = meta[other.url]
          [-(cats & om[:cats]).size, -om[:rating], -om[:date]]
        end.first(3)

        same_state.each { |p| used[p.url] = true }

        same_zone = []
        if same_state.size < 3 && ZONE_ORDER.include?(zone)
          needed = 3 - same_state.size
          same_zone = dest_posts.select do |other|
            !used[other.url] && meta[other.url][:zone] == zone
          end.sort_by do |other|
            om = meta[other.url]
            [-(cats & om[:cats]).size, -om[:rating], -om[:date]]
          end.first(needed)
          same_zone.each { |p| used[p.url] = true }
        end

        geo_items = (same_state + same_zone).map do |p|
          {
            "post" => p,
            "badge" => meta[p.url][:state],
            "sub" => Array(p.data["categories"]).first(2).join(" · ")
          }
        end

        geo_heading =
          if !same_state.empty? && same_zone.empty?
            "More Destinations in #{state}"
          elsif !same_state.empty? && !same_zone.empty?
            "More Destinations in #{state} & #{zone}"
          elsif !same_zone.empty?
            "More Destinations in #{zone}"
          else
            nil
          end

        # Bucket 2: Similar Category Getaways from OTHER states (zero overlap with Bucket 1)
        similar_candidates = dest_posts.select do |other|
          next false if used[other.url]
          om = meta[other.url]
          next false if !state.empty? && om[:state] == state
          (cats & om[:cats]).size >= 1
        end.sort_by do |other|
          om = meta[other.url]
          shared = (cats & om[:cats]).size
          # Prefer matching primary category first, then total overlap, then rating & recency
          primary_match = (!cats.empty? && om[:cats].include?(cats.first)) ? 1 : 0
          [-primary_match, -shared, -om[:rating], -om[:date]]
        end.first(3)

        similar_items = similar_candidates.map do |p|
          om = meta[p.url]
          shared_cats = (cats & om[:cats]).first(2)
          {
            "post" => p,
            "badge" => om[:state],
            "sub" => shared_cats.join(" · ")
          }
        end

        similar_heading =
          if !cats.empty?
            "Similar #{cats.first} Getaways Across India"
          else
            "Similar Travel Guides Across India"
          end

        guide_url = ZONE_ORDER.include?(zone) ? zones_data.dig(zone, "guide_url").to_s.strip : ""
        states_data = site.data["states"] || {}
        state_url = (!state.empty? && states_data.key?(state)) ? "/places-to-visit-in-#{Jekyll::Utils.slugify(state)}/" : ""
        zone_url = ZONE_ORDER.include?(zone) ? "/places-to-visit-in-#{Jekyll::Utils.slugify(zone)}/" : ""

        post.data["related_geo_heading"] = geo_heading
        post.data["related_geo_items"] = geo_items
        post.data["related_geo_all_label"] =
          if !same_state.empty? && !state_url.empty?
            "All #{state} guides"
          elsif !zone_url.empty?
            "All #{zone} guides"
          else
            nil
          end
        post.data["related_geo_all_url"] =
          if !same_state.empty? && !state_url.empty?
            state_url
          elsif !zone_url.empty?
            zone_url
          else
            nil
          end
        post.data["related_similar_heading"] = similar_heading
        post.data["related_similar_items"] = similar_items
        post.data["related_state_name"] = state_url.empty? ? nil : state
        post.data["related_state_url"] = state_url.empty? ? nil : state_url
        post.data["related_zone_name"] = zone_url.empty? ? nil : zone
        post.data["related_zone_url"] = zone_url.empty? ? nil : zone_url
        if !guide_url.empty?
          post.data["related_zone_guide"] = { "zone" => zone, "url" => guide_url }
        end
      end
    end

    private

    def destination_post?(post)
      qf = post.data["quick_facts"]
      qf.is_a?(Hash) && !qf.empty? && !post.url.include?("trip-planning-")
    end

    def state_for(post)
      st = post.data.dig("quick_facts", "state").to_s.strip
      return st unless st.empty?
      tags = Array(post.data["tags"]).reject { |t| ZONE_ORDER.include?(t) }
      tags.first.to_s.strip
    end

    def zone_for(post, zones_data)
      tags = Array(post.data["tags"])
      ZONE_ORDER.each do |z|
        return z if tags.include?(z)
        states = Array(zones_data.dig(z, "states"))
        return z if (tags & states).any?
      end
      "International"
    end
  end
end
