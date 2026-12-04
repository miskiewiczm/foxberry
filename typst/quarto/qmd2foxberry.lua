-- qmd2foxberry.lua: Quarto/Reveal (.qmd) -> Typst with the Foxberry theme (Touying).
-- Quarto classes become theme functions; everything else is left to the Pandoc Typst writer.

local function raw(s) return pandoc.RawBlock("typst", s) end
local function inl(inlines) -- inlines -> Typst source
  return pandoc.write(pandoc.Pandoc({ pandoc.Plain(inlines) }), "typst"):gsub("%s+$", "")
end
local function wrap(open, blocks, close)
  local out = pandoc.Blocks({ raw(open) })
  out:extend(blocks)
  out:insert(raw(close))
  return out
end

local CALLOUT = { ["callout-note"] = "note", ["callout-tip"] = "tip", ["callout-warning"] = "warning",
  ["callout-caution"] = "caution", ["callout-important"] = "important" }

-- chapter: ## X {.chapter-design} -> = X (a section slide in Touying)
function Header(h)
  if h.level == 2 and h.classes:includes("chapter-design") then
    h.level = 1
    h.classes = {}
  end
  return h
end

-- an image alone in a paragraph -> centered, with its alt text
local function centered_image(img)
  local args = { string.format('"%s"', img.src) }
  if img.attributes.width then table.insert(args, "width: " .. img.attributes.width) end
  local alt = img.attributes["fig-alt"]
  if alt then table.insert(args, string.format('alt: "%s"', alt:gsub('"', '\\"'))) end
  return raw(string.format("#align(center, image(%s))", table.concat(args, ", ")))
end

function Para(p)
  if #p.content == 1 and p.content[1].t == "Image" then return centered_image(p.content[1]) end
end

-- Quarto math environments: ::: {#thm-x} ## Title … ::: -> #theorem(title: [Title], label: <thm-x>)[…]
local ENV = { def = "definition", thm = "theorem", lem = "lemma", cor = "corollary", exm = "example", exr = "example" }
local function env_prefix(id) return id:match("^(%a+)%-") end

local function titled(fn, d, extra)
  local args, body = {}, d.content
  if body[1] and body[1].t == "Header" then
    table.insert(args, "title: [" .. inl(body[1].content) .. "]")
    body = pandoc.Blocks({ table.unpack(body, 2) })
  end
  if extra then table.insert(args, extra) end
  return wrap("#" .. fn .. "(" .. table.concat(args, ", ") .. ")[", body, "]")
end

-- @thm-x -> thm-ref(<thm-x>), -@thm-x -> number only; other citations are left alone
function Cite(c)
  local cit = c.citations[1]
  if #c.citations == 1 and ENV[env_prefix(cit.id) or ""] then
    local opt = cit.mode == "SuppressAuthor" and ", name: false" or ""
    return pandoc.RawInline("typst", "#thm-ref(<" .. cit.id .. ">" .. opt .. ")")
  end
end

function Div(d)
  local c = d.classes
  local env = ENV[env_prefix(d.identifier) or ""]
  if env then return titled(env, d, "label: <" .. d.identifier .. ">") end
  if c:includes("proof") and c:includes("remark") then return titled("remark", d) end
  if c:includes("remark") then return titled("remark", d) end
  if c:includes("proof") then return titled("proof", d) end
  for cls, fn in pairs(CALLOUT) do
    if c:includes(cls) then
      local title, body = "none", d.content
      if body[1] and body[1].t == "Header" then
        title = "[" .. inl(body[1].content) .. "]"
        body = pandoc.Blocks({ table.unpack(body, 2) })
      end
      return wrap("#" .. fn .. "(" .. title .. ")[", body, "]")
    end
  end
  if c:includes("takeaway") then return wrap("#takeaway[", d.content, "]") end
  if c:includes("source") then return wrap("#source[", d.content, "]") end
  if c:includes("notes") then return wrap("#speaker-note[", d.content, "]") end
  if c:includes("chapter-lead") then return d.content end
  if c:includes("compact") then return wrap("#[#set text(.9em)", d.content, "]") end
  if c:includes("card-grid") then
    local out = pandoc.Blocks({ raw("#cards(") })
    for _, card in ipairs(d.content) do
      if card.t == "Div" then
        out:insert(raw("["))
        out:extend(card.content)
        out:insert(raw("],"))
      end
    end
    out:insert(raw(")"))
    return out
  end
  if c:includes("columns") then
    local widths, cols = {}, {}
    for _, col in ipairs(d.content) do
      if col.t == "Div" and col.classes:includes("column") then
        local w = (col.attributes.width or "50%"):gsub("%%", "")
        table.insert(widths, w .. "fr")
        table.insert(cols, col.content)
      end
    end
    local out = pandoc.Blocks({ raw("#grid(columns: (" .. table.concat(widths, ", ") .. ",), gutter: 1.6em,") })
    for _, blocks in ipairs(cols) do
      -- in a narrow column justification stretches the spaces between words
      out:insert(raw("[#set par(justify: false)"))
      out:extend(blocks)
      out:insert(raw("],"))
    end
    out:insert(raw(")"))
    return out
  end
end
