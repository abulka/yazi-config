local get_hovered = ya.sync(function()
	local h = cx.active.current.hovered
	if not h then
		return nil
	end
	return {
		url = tostring(h.url),
		name = h.name,
		is_dir = h.cha.is_dir,
	}
end)

local function fmt_size(n)
	if n < 1024 then
		return n .. " B"
	elseif n < 1024 * 1024 then
		return string.format("%.1f KB", n / 1024)
	elseif n < 1024 * 1024 * 1024 then
		return string.format("%.1f MB", n / (1024 * 1024))
	end
	return string.format("%.1f GB", n / (1024 * 1024 * 1024))
end

return {
	entry = function()
		ya.dbg("cc: entry start")
		local h = get_hovered()
		ya.dbg("cc: hovered resolved:", h)
		if not h then
			ya.notify { title = "Copy contents", content = "No file under cursor", level = "warn", timeout = 3 }
			return
		end

		if h.is_dir then
			ya.notify { title = "Copy contents", content = h.name .. " is a directory", level = "warn", timeout = 3 }
			return
		end

		local f, err = io.open(h.url, "r")
		ya.dbg("cc: io.open result:", f, err)
		if not f then
			ya.notify { title = "Copy contents failed", content = tostring(err), level = "error", timeout = 5 }
			return
		end
		local data = f:read("*a") or ""
		f:close()
		ya.dbg("cc: read", #data, "bytes")

		ya.clipboard(data)
		ya.dbg("cc: clipboard set")

		ya.notify {
			title = "Copied to clipboard",
			content = string.format("%s (%s)", h.name, fmt_size(#data)),
			timeout = 2,
		}
		ya.dbg("cc: done")
	end,
}