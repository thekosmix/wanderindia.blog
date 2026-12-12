---
layout: null
sitemap: false
---
{% assign counter = 0 %}
var documents = [{% for p in site.posts %}{% assign tags_str = p.tags | join: " " %}{% assign cats_str = p.categories | join: " " %}{% assign body_clean = p.content | strip_html | strip_newlines | replace: "  ", " " | truncate: 1600 %}{% capture full_body %}{{ p.description }} {{ tags_str }} {{ cats_str }} {{ body_clean }}{% endcapture %}{% if counter > 0 %},{% endif %}{
    "id": {{ counter }},
    "url": {{ p.url | prepend: site.baseurl | prepend: site.url | jsonify }},
    "title": {{ p.title | jsonify }},
    "body": {{ full_body | strip | jsonify }}
}{% assign counter = counter | plus: 1 %}{% endfor %}{% for p in site.pages %}{% if p.layout == 'page' and p.title %}{% assign page_clean = p.content | strip_html | strip_newlines | replace: "  ", " " | truncate: 1000 %}{% capture full_page %}{{ p.description }} {{ page_clean }}{% endcapture %}{% if counter > 0 %},{% endif %}{
    "id": {{ counter }},
    "url": {{ p.url | prepend: site.baseurl | prepend: site.url | jsonify }},
    "title": {{ p.title | jsonify }},
    "body": {{ full_page | strip | jsonify }}
}{% assign counter = counter | plus: 1 %}{% endif %}{% endfor %}];

var _lunrIdx = null;
function getLunrIndex() {
    if (!_lunrIdx) {
        _lunrIdx = lunr(function () {
            this.ref('id');
            this.field('title', { boost: 10 });
            this.field('body');
            documents.forEach(function (doc) {
                this.add(doc);
            }, this);
        });
    }
    return _lunrIdx;
}

function escapeHtml(str) {
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
}

function closeLunrModal() {
    var box = document.getElementById('lunrsearchresults');
    if (box) box.style.display = 'none';
    document.body.classList.remove('modal-open');
}

window.lunr_search_ready = function (term) {
    var box = document.getElementById('lunrsearchresults');
    if (!box) return false;
    box.style.display = 'block';
    document.body.classList.add('modal-open');

    var safeTerm = escapeHtml(term || '');
    box.innerHTML =
        '<div id="resultsmodal" class="modal fade show d-block" tabindex="-1" role="dialog" aria-labelledby="resultsmodal" style="background: rgba(0,0,0,0.45);">' +
        '<div class="modal-dialog modal-dialog-scrollable shadow-lg" role="document">' +
        '<div class="modal-content">' +
        '<div class="modal-header" id="modtit">' +
        '<h5 class="modal-title">Search results for \'' + safeTerm + '\'</h5>' +
        '<button type="button" class="close" data-lunr-close aria-label="Close">&times;</button>' +
        '</div>' +
        '<div class="modal-body"><ul class="mb-0 pl-3"></ul></div>' +
        '<div class="modal-footer"><button type="button" class="btn btn-sm btn-secondary" data-lunr-close>Close</button></div>' +
        '</div></div></div>';

    var list = box.querySelector('ul');
    if (term && term.trim()) {
        var results = [];
        try {
            results = getLunrIndex().search(term.trim());
        } catch (e) {
            results = [];
        }
        if (results.length > 0) {
            var html = '';
            for (var i = 0; i < Math.min(results.length, 20); i++) {
                var doc = documents[results[i].ref];
                if (!doc) continue;
                var snippet = escapeHtml((doc.body || '').substring(0, 160)) + '...';
                html += '<li class="lunrsearchresult mb-2"><a href="' + escapeHtml(doc.url) + '">' +
                    '<span class="title font-weight-bold">' + escapeHtml(doc.title) + '</span><br />' +
                    '<small><span class="body">' + snippet + '</span><br />' +
                    '<span class="url">' + escapeHtml(doc.url) + '</span></small></a></li>';
            }
            list.innerHTML = html;
        } else {
            list.innerHTML = '<li class="lunrsearchresult">Sorry, no results found. Close &amp; try a different search!</li>';
        }
    }

    box.querySelectorAll('[data-lunr-close]').forEach(function (btn) {
        btn.addEventListener('click', closeLunrModal);
    });
    var modal = document.getElementById('resultsmodal');
    if (modal) {
        modal.addEventListener('click', function (e) {
            if (e.target === modal) closeLunrModal();
        });
    }
    return false;
};

document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') closeLunrModal();
});
