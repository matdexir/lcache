local RingBuffer = require("ring_buffer")

local Cache = {}
Cache.__index = Cache

function Cache.new(default_ttl, capacity)
	local capacity = capacity or math.huge
	local self = setmetatable({
		data = {},
		default_ttl = default_ttl or 3600,
		capacity = capacity,
		current_size = 0,
		ring_buffer = RingBuffer.new(capacity),
	}, Cache)

	return self
end

function Cache:set(key, value, ttl)
	ttl = ttl or self.default_ttl

	local expiration_time = os.time() + ttl
	local current_time = os.time()

	self.ring_buffer.write({
		key = key,
		value = value,
		expires = expiration_time,
	})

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
