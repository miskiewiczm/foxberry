-- Quarto custom nodes -> Foxberry functions. Quarto parses callouts and theorems into its own
-- nodes before user filters run, so they are matched here by node type, not by Div class.
local function raw(s) return pandoc.RawBlock("typst", s) end
local function inl(x)
  local blocks = pandoc.utils.type(x) == "Inlines" and { pandoc.Plain(x) } or x
  return pandoc.write(pandoc.Pandoc(blocks), "typst"):gsub("%s+$", "")
end
local function blocks_of(x)
  if pandoc.utils.type(x) == "Blocks" then return x end
  if x.t == "Div" then return x.content end
  return pandoc.Blocks({ x })
end
local function has_text(x) return x ~= nil and #pandoc.utils.stringify(x) > 0 end
local function wrap(open, body, close)
  local out = pandoc.Blocks({ raw(open) }); out:extend(blocks_of(body)); out:insert(raw(close)); return out
end
local CALLOUT = { note = "note", tip = "tip", warning = "warning", caution = "caution", important = "important" }
local ENV = { def = "definition", thm = "theorem", lem = "lemma", cor = "corollary", exm = "example", exr = "example" }
local function prefix(id) return (id or ""):match("^(%a+)%-") end
return {
  {
    Callout = function(c)
      local title = has_text(c.title) and ("[" .. inl(c.title) .. "]") or "none"
      return wrap("#" .. (CALLOUT[c.type] or "note") .. "(" .. title .. ")[", c.content, "]")
    end,
    Theorem = function(t)
      local env = ENV[prefix(t.identifier)]
      if not env then return nil end
      local args = {}
      if has_text(t.name) then table.insert(args, "title: [" .. inl(t.name) .. "]") end
      table.insert(args, "label: <" .. t.identifier .. ">")
      return wrap("#" .. env .. "(" .. table.concat(args, ", ") .. ")[", t.div, "]")
    end,
    Proof = function(p)
      local title = has_text(p.name) and ("title: [" .. inl(p.name) .. "]") or ""
      return wrap("#" .. (p.type == "Proof" and "proof" or "remark") .. "(" .. title .. ")[", p.div, "]")
    end,
    -- @thm-x -> thm-ref(<thm-x>), -@thm-x -> the number only
    Cite = function(c)
      local cit = c.citations[1]
      if #c.citations == 1 and ENV[prefix(cit.id)] then
        local opt = cit.mode == "SuppressAuthor" and ", name: false" or ""
        return pandoc.RawInline("typst", "#thm-ref(<" .. cit.id .. ">" .. opt .. ")")
      end
    end,
  },
}
