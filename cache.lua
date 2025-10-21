local Cache = {}
Cache.__index = Cache

function Cache.new(default_ttl)
	local self = setmetatable({
		data = {},
		default_ttl = default_ttl or 3600,
	}, Cache)

	return self
end

function Cache:set(key, value, ttl)
	ttl = ttl or self.default_ttl
	local expiration_time = os.time() + ttl

	self.data[key] = {
		value = value,
		expires = expiration_time,
	}
end

function Cache:get(key)
	local entry = self.data[key]
	local current_time = os.time()

	if entry then
		if entry.expires < current_time then
			self:remove(key)
			return nil, false
		else
			return entry.value, true
		end
	end

	return nil, false
end

function Cache:remove(key)
	self.data[key] = nil
end

function Cache:clear()
	self.data = {}
end

function Cache:count()
	local count = 0
	for _ in pairs(self.data) do
		count = count + 1
	end
	return count
end

return Cache
