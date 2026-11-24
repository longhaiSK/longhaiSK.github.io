-- Typst counterpart of the .hang-indent rule in mystyles.css. Inside a
-- ::: {.hang-indent} div, each paragraph's first line (a bold label such as
-- "Address") stays at the margin and the lines after its hard line breaks
-- are indented, using Typst's paragraph hanging indent.

function Div(el)
  if not el.classes:includes("hang-indent") or not quarto.doc.is_format("typst") then
    return nil
  end

  local blocks = { pandoc.RawBlock("typst", "#block[\n#set par(hanging-indent: 2.5em)") }
  for _, block in ipairs(el.content) do
    table.insert(blocks, block)
  end
  table.insert(blocks, pandoc.RawBlock("typst", "]"))
  return blocks
end
