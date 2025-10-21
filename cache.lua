local Cache = {}
Cache.__index = Cache

function Cache.new(default_ttl, size)
	local self = setmetatable({
		data = {},
		default_ttl = default_ttl or 3600,
		default_size = size or 10e9,
		current_size = 0,
	}, Cache)

	return self
end

function Cache:set(key, value, ttl)
	ttl = ttl or self.default_ttl

	local expiration_time = os.time() + ttl
	local current_time = os.time()

	-- Check if we need to evict
	if self.current_size == self.default_ttl then
		for key, data in pairs(self.data) do
			if data.expires < current_time then
				self:remove(key)
			end
		end
	end

	self.data[key] = {
		value = value,
		expires = expiration_time,
	}
	self.current_size = self.current_size + 1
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
	self.current_size = self.current_size - 1
end

function Cache:clear()
	self.data = {}
	self.current_size = 0
end

function Cache:count()
	return self.current_size
end

return Cache
