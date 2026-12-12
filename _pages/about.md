---
layout: page
title: About Wander India
seo_title: "About Wander India & Siddharth Kumar — India Travel Guides & Local Guide"
description: "About Siddharth Kumar, founder of Wander India (wanderindia.blog) — Level-9 Google Local Guide (46M+ views) sharing unaltered travel photography and first-hand itineraries across 30 Indian states and UTs."
author: sid
date: 2025-01-17
last_modified_at: 2026-12-12
permalink: /about/
comments: true
---

<div class="about-wrapper">

    <p class="lead">Welcome to <strong>Wander India</strong> (<a href="{{ site.baseurl }}/">wanderindia.blog</a>), created by <strong>Siddharth Kumar</strong>. Nature is beautiful, and so are the people and places shaped across India. Through first-hand itineraries and unaltered photos, I take you across 
    <a href="{{site.baseurl}}/trips-and-travel-categories/mountain/">mountains</a>, 
    <a href="{{site.baseurl}}/trips-and-travel-categories/river-backwaters/">rivers</a>, 
    <a href="{{site.baseurl}}/trips-and-travel-categories/beach/">sea-shores</a>, 
    <a href="{{site.baseurl}}/trips-and-travel-categories/modern-architecture/">cities</a>, 
    <a href="{{site.baseurl}}/trips-and-travel-categories/hill-station/">hill stations</a>, 
    <a href="{{site.baseurl}}/trips-and-travel-categories/monuments-forts/">monuments</a>, and much more across the country.</p>

    <div class="p-3 mb-4 rounded" style="background: #f8fafc; border-left: 4px solid #00ab6b;">
        <strong>Editorial &amp; Photography Standards:</strong> Every destination guide on Wander India is based on personal visits. All pictures are unaltered—captured on a phone camera with zero filters or cosmetic edits—so what you see here matches what you experience on the ground.
    </div>
    
    <p>Below is my verified travel footprint across India. So far I've explored <strong>30 states and UTs out of 36</strong>. I also contribute on Google Maps as a <strong>Level-9 Local Guide</strong>, where my shared images &amp; reviews have crossed <a href="https://www.google.co.in/maps/contrib/118147622802569594383" target="_blank" rel="noopener">46Mn+ views</a>.</p>

    <div class="row about-maps-grid my-4">
        <div class="col-sm-6 col-12 mb-4">
            <div class="about-map-card h-100 rounded shadow-sm overflow-hidden border">
                <img src="{% if site.cdnurl %}{{ site.cdnurl }}{% else %}{{ site.baseurl }}{% endif %}/assets/images/google-location-marker.webp" loading="lazy" class="img-fluid w-100" alt="Locations travelled in last 5 years">
            </div>
        </div>
        <div class="col-sm-6 col-12 mb-4">
            <div class="about-map-card h-100 rounded shadow-sm overflow-hidden border">
                <img src="{% if site.cdnurl %}{{ site.cdnurl }}{% else %}{{ site.baseurl }}{% endif %}/assets/images/google-heat-map.webp" loading="lazy" class="img-fluid w-100" alt="All time Google heatmap of travelled places">
            </div>
        </div>
        <div class="col-sm-6 col-12 mb-4">
            <div class="about-map-card h-100 rounded shadow-sm overflow-hidden border">
                <img src="{% if site.cdnurl %}{{ site.cdnurl }}{% else %}{{ site.baseurl }}{% endif %}/assets/images/google-all-time.webp" loading="lazy" class="img-fluid w-100" alt="All time Google data of travelled places">
            </div>
        </div>
        <div class="col-sm-6 col-12 mb-4">
            <div class="about-map-card h-100 rounded shadow-sm overflow-hidden border">
                <img src="{% if site.cdnurl %}{{ site.cdnurl }}{% else %}{{ site.baseurl }}{% endif %}/assets/images/google-stats.webp" loading="lazy" class="img-fluid w-100" alt="All time Google stats of viewed places">
            </div>
        </div>
    </div>

    <div class="about-links-section my-4 pt-3 border-top">
        <div class="d-flex flex-wrap" style="gap: 10px;">
            <a href="{{site.authors.sid.web}}" class="btn btn-sm btn-outline-dark rounded-pill px-3 py-2 font-weight-bold" target="_blank" rel="noopener">My portfolio &rarr;</a>
            <a href="{{site.authors.sid.blog}}" class="btn btn-sm btn-outline-dark rounded-pill px-3 py-2 font-weight-bold" target="_blank" rel="noopener">My technology blog &rarr;</a>
            <a href="{{site.authors.sid.venture}}" class="btn btn-sm btn-outline-dark rounded-pill px-3 py-2 font-weight-bold" target="_blank" rel="noopener">Kids Scroll &rarr;</a>
            <a href="{{site.authors.sid.jg}}" class="btn btn-sm btn-outline-dark rounded-pill px-3 py-2 font-weight-bold" target="_blank" rel="noopener">Junior Genius &rarr;</a>
        </div>
    </div>

    <p class="text-muted small mt-4">Thanks to <a target="_blank" rel="noopener" href="https://github.com/wowthemesnet/mediumish-theme-jekyll">Mediumish-theme-jekyll</a> for creating this amazing jekyll theme</p>

</div>

<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "ProfilePage",
      "@id": "{{ site.url }}/about/#profilepage",
      "url": "{{ site.url }}/about/",
      "name": "About Wander India & Siddharth Kumar",
      "dateCreated": "2025-01-17T00:00:00+05:30",
      "dateModified": "{{ page.last_modified_at | date_to_xmlschema }}",
      "mainEntity": {
        "@id": "{{ site.url }}/#author"
      }
    },
    {
      "@type": "Person",
      "@id": "{{ site.url }}/#author",
      "name": {{ site.authors.sid.name | jsonify }},
      "alternateName": ["Siddharth", "thekosmix"],
      "url": "{{ site.url }}/about/",
      "description": "Founder of Wander India (wanderindia.blog), software engineer, Level-9 Google Local Guide with 46M+ views, and first-hand traveler across 30 Indian states and UTs.",
      "image": "https://www.gravatar.com/avatar/{{ site.authors.sid.gravatar }}?s=256&d=mm&r=x",
      "sameAs": {{ site.social.links | jsonify }},
      "worksFor": {
        "@id": "{{ site.url }}/#organization"
      },
      "knowsAbout": [
        "India Travel",
        "Indian Hill Stations",
        "Himalayan Road Trips",
        "South India Heritage & Temples",
        "North-East India Travel",
        "Indian Wildlife & National Parks",
        "Unaltered Travel Photography"
      ]
    },
    {
      "@type": "Organization",
      "@id": "{{ site.url }}/#organization",
      "name": "Wander India",
      "alternateName": ["wanderindia.blog", "Wander India Blog", "Experiences of a Traveller"],
      "url": "{{ site.url }}/",
      "logo": {
        "@type": "ImageObject",
        "url": "{{ site.url }}/{{ site.logo }}"
      },
      "founder": {
        "@id": "{{ site.url }}/#author"
      },
      "sameAs": {{ site.social.links | jsonify }}
    }
  ]
}
</script>

<style>
.about-wrapper {
    max-width: 820px;
    margin: 0 auto;
}
.about-map-card {
    background: #ffffff;
    transition: transform 0.25s ease, box-shadow 0.25s ease;
}
.about-map-card:hover {
    transform: translateY(-3px);
    box-shadow: 0 8px 20px rgba(0,0,0,0.08) !important;
}
.about-map-card img {
    display: block;
    width: 100%;
    height: auto;
    object-fit: cover;
}
</style>
