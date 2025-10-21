local cache = require("cache").new(3600)
local KEY_COUNT = 10000

local keys = {}

for i = 1, KEY_COUNT do
	keys[i] = "key_" .. i
end
local value = "some_data"

local function benchmark_set()
	for i = 1, KEY_COUNT do
		cache:set(keys[i], value)
	end
end

local function benchmark_get()
	for i = 1, KEY_COUNT do
		cache:get(keys[i])
	end
end

local function benchmark_remove()
	for i = 1, KEY_COUNT do
		cache:remove(keys[i])
	end
end

local os_clock = os.clock

local function run_test(name, func, num_runs)
	local start_time = os_clock()
	for i = 1, num_runs do
		func()
	end
	local total_time = os_clock() - start_time

	local total_ops = num_runs * KEY_COUNT
	local ops_per_sec = total_ops / total_time
	local latency_ms = (total_time / total_ops) * 1000000

	print(
		string.format(
			"== %s ==\n"
				.. "Total Operations: %d\n"
				.. "Total Time: %.4f seconds\n"
				.. "Throughput: %.0f ops/sec(operations per second)\n"
				.. "Latency: %.2f µs (microseconds) per operation",
			name,
			total_ops,
			total_time,
			ops_per_sec,
			latency_ms
		)
	)
end

print("Starting Warm-up...")
benchmark_set()
benchmark_get()

print("Starting Benchmarks...")
run_test("Set Latency/Throughput", benchmark_set, 10)

benchmark_set()

run_test("Get Latency/Throughput", benchmark_get, 50)

run_test("Remove Latency/Throughput", benchmark_remove, 10)
