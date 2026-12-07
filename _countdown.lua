-- _countdown.lua: numbered lists that count down to 1, shown as [12], [11], ..., [1].
--
-- Write the items as an ordinary Markdown numbered list. The numbers you type
-- don't matter, so "1." for every item is fine:
--
--   ## 12. PAPERS IN REFEREED JOURNALS
--
--   **2025**
--
--   1. Newest paper ...
--
--   1. Next paper ...
--
--   **2024**
--
--   1. Older paper ...
--
-- All numbered items between two headings form one countdown, even when lines
-- like **2024** split them into several lists: the first item gets the total
-- and the last gets 1. A line `<!-- new list -->` starts a new countdown
-- without a heading. Lists nested inside list items are left alone.
--
-- An HTML <ol> or a Typst enum always counts up, so each item becomes a list of
-- its own that starts at its number. mystyles.css shows the numbers as [n] in
-- HTML; the Typst rules below do the same in the PDF.
--
-- Every number is known on the first render: no R and no second pass needed.

local NEW_LIST = "^%s*<!%-%-%s*new list%s*%-%->%s*$"

local TYPST_RULES = [[
// Tables inside figures may break across pages
#show figure: set block(breakable: true)

// Spacing and indents of lists
#set enum(indent: 1em, body-indent: 0.75em)
#set list(indent: 2em, body-indent: 0.75em)
#show list: it => {
  set list(indent: 1em)
  it
}

// Numbers as [n], keeping each list's start number
#show enum: it => {
  set list(indent: 1em)
  if it.numbering == "[1]" {
    it
  } else {
    enum(numbering: "[1]", start: it.start, ..it.children)
  }
}
]]

local function starts_countdown(b)
  return b.t == "Header"
      or (b.t == "RawBlock" and b.format == "html" and b.text:match(NEW_LIST) ~= nil)
end

-- Pass 1: count the items of each countdown, in document order.
local function count(blocks, st)
  for _, b in ipairs(blocks) do
    if starts_countdown(b) then
      st.group = st.group + 1
    elseif b.t == "OrderedList" then
      st.total[st.group] = (st.total[st.group] or 0) + #b.content
    elseif b.t == "Div" then
      count(b.content, st)
    end
  end
end

-- Pass 2: split each list into single-item lists numbered total, ..., 1.
local function number(blocks, st)
  local out = pandoc.Blocks({})
  for _, b in ipairs(blocks) do
    if starts_countdown(b) then
      st.group = st.group + 1
      out:insert(b)
    elseif b.t == "OrderedList" then
      local split = #b.content > 1
      for _, item in ipairs(b.content) do
        st.done[st.group] = (st.done[st.group] or 0) + 1
        local n = st.total[st.group] - st.done[st.group] + 1
        -- An item alone in its list is "tight": a one-paragraph item renders
        -- as plain text, not as <p>, just as when it was written on its own.
        if split and #item == 1 and item[1].t == "Para" then
          item = {pandoc.Plain(item[1].content)}
        end
        out:insert(pandoc.OrderedList({item},
          pandoc.ListAttributes(n, "Decimal", "Period")))
      end
    elseif b.t == "Div" then
      b.content = number(b.content, st)
      out:insert(b)
    else
      out:insert(b)
    end
  end
  return out
end

function Pandoc(doc)
  local st = {group = 0, total = {}}
  count(doc.blocks, st)
  st.group, st.done = 0, {}
  doc.blocks = number(doc.blocks, st)
  if quarto.doc.is_format("typst") then
    doc.blocks:insert(1, pandoc.RawBlock("typst", TYPST_RULES))
  end
  return doc
end
