-- Adds the profweb scripts, styles and icon fonts to every HTML page.
--
-- A page that uses no Font Awesome or Academicons icons can leave those two
-- icon fonts out with `icon-fonts: false` in its YAML. This matters with
-- `embed-resources: true` (e.g. the CV), where embedding them adds about 7 MB.
function Pandoc(doc)
  local links = nil
  if doc.meta["icon-fonts"] ~= false then
    links = {
      { href = "https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css", rel = "stylesheet" },
      { href = "https://cdn.jsdelivr.net/gh/jpswalsh/academicons@1/css/academicons.min.css", rel = "stylesheet" }
    }
  end
  quarto.doc.add_html_dependency({
    name = "profweb",
    version = "1.0.0",
    scripts = {"loadtoc.js", "trunurl.js", "hideimage.js"},
    stylesheets = {"mystyles.css", "iconstyles.css"},
    resources = {"logo.png"},
    links = links
  })
  return doc
end
