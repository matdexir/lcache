local RingBuffer = {}
RingBuffer.__index = RingBuffer

function RingBuffer.new(default_cap)
	local cap = default_cap or math.huge
	local self = setmetatable({
		items = {},
		front = 1,
		back = 1,
		cap = cap,
		size = 0,
	}, RingBuffer)

	return self
end

function RingBuffer:write(item)
	self.items[self.back] = item

	if self.size < self.cap then
		self.size = self.size + 1
	else
		self.front = self.front % self.cap + 1
	end

	self.back = self.back % self.cap + 1
end

function RingBuffer:read()
	if self.size == 0 then
		return nil
	end

	local item = self.items[self.front]
	self.items[self.front] = nil

	self.front = self.front % self.cap + 1
	self.size = self.size - 1

	return item
end

function RingBuffer:empty()
	return self.size == 0
end

function RingBuffer:full()
	return self.size == self.cap
end

return RingBuffer
