-- _coursecards.lua: builds course cards from plain Markdown.
--
-- Usage in a .qmd:
--   ::: {.btn-grid .course-grid}
--
--   ![](images/icons/stat245.svg) [STAT 245: Introduction to Statistical Methods](teaching/stat245/)
--
--   ![](images/icons/stat348.svg) [STAT 348: Sampling Techniques](https://longhaisk.github.io/sampling/){.highlight}
--   *Elements of Sampling Survey*
--   [Book](https://longhaisk.github.io/sampling/sampling_book/)
--   [PDF](https://longhaisk.github.io/sampling/sampling_book/Elements-of-Sampling-Survey.pdf)
--   [Slides](https://longhaisk.github.io/sampling/sampling_slides/)
--   [Apps](https://longhaisk.github.io/sampling/shinylives_sampling/)
--
--   :::
--
-- Each paragraph inside the div becomes one card:
--   * the image is the card icon;
--   * the first link is the course; the whole card links to it
--     ({.highlight} gives the card the orange highlight);
--   * *italic text* is the textbook title, shown in the Book / PDF hover hints;
--   * the remaining links become icon-only buttons, chosen by their text:
--     Book, PDF, Slides or Apps.
-- Card styles (.course-card, .book-links) are in _extensions/profweb/mystyles.css.

local buttons = {
  Book   = {icon = "bi-book",             hint = "Book in HTML"},
  PDF    = {icon = "bi-file-earmark-pdf", hint = "Book in PDF"},
  Slides = {icon = "bi-easel",            hint = "Slides"},
  Apps   = {icon = "bi-play-btn",         hint = "Shinylive Apps"},
}

local function esc(s)
  return (s:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function button(link, book)
  local label = pandoc.utils.stringify(link.content)
  local b = buttons[label]
  if not b then
    io.stderr:write("_coursecards.lua: unknown button '" .. label .. "' (use Book, PDF, Slides or Apps)\n")
    return string.format('<a href="%s" target="_blank">%s</a>', esc(link.target), esc(label))
  end
  local hint = b.hint
  if book and (label == "Book" or label == "PDF") then hint = hint .. ": " .. book end
  return string.format('<a href="%s" target="_blank" title="%s" aria-label="%s"><i class="bi %s"></i></a>',
                       esc(link.target), esc(hint), esc(hint), b.icon)
end

local function card(para)
  local icon, course, book, links = nil, nil, nil, {}
  for _, el in ipairs(para.content) do
    if el.t == "Image" and not icon then
      icon = el.src
    elseif el.t == "Emph" then
      book = pandoc.utils.stringify(el)
    elseif el.t == "Link" then
      if course then table.insert(links, el) else course = el end
    end
  end
  if not course then return nil end

  local cls = course.classes:includes("highlight") and "course-card highlight" or "course-card"
  local html = '<div class="' .. cls .. '">'
  if icon then html = html .. '<img src="' .. esc(icon) .. '" alt="">' end
  html = html .. '<div class="course-body"><a class="course-title" href="' .. esc(course.target) .. '">'
              .. esc(pandoc.utils.stringify(course.content)) .. '</a>'
  if #links > 0 then
    html = html .. '<div class="book-links">'
    for _, l in ipairs(links) do html = html .. button(l, book) end
    html = html .. '</div>'
  end
  return pandoc.RawBlock("html", html .. '</div></div>')
end

function Div(div)
  if not div.classes:includes("course-grid") or not FORMAT:match("html") then return nil end
  for i, blk in ipairs(div.content) do
    if blk.t == "Para" or blk.t == "Plain" then
      div.content[i] = card(blk) or blk
    end
  end
  return div
end
