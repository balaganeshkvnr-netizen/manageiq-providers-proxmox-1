class ManageIQ::Providers::Proxmox::InfraManager::MetricsCapture < ManageIQ::Providers::InfraManager::MetricsCapture
  include ManageIQ::Providers::Proxmox::BaseMetricsCapture

  COUNTERS = {
    "cpu_usage_rate_average"         => {
      :counter_key           => "cpu_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "mem_usage_absolute_average"     => {
      :counter_key           => "mem_usage_absolute_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "disk_usage_rate_average"        => {
      :counter_key           => "disk_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "net_usage_rate_average"         => {
      :counter_key           => "net_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "disk_read_usage_rate_average"   => {
      :counter_key           => "disk_read_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "disk_write_usage_rate_average"  => {
      :counter_key           => "disk_write_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "net_in_usage_rate_average"      => {
      :counter_key           => "net_in_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "net_out_usage_rate_average"     => {
      :counter_key           => "net_out_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "cpu_pressure_some_average"      => {
      :counter_key           => "cpu_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "cpu_pressure_full_average"      => {
      :counter_key           => "cpu_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "memory_pressure_some_average"   => {
      :counter_key           => "memory_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "memory_pressure_full_average"   => {
      :counter_key           => "memory_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "io_pressure_some_average"       => {
      :counter_key           => "io_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "io_pressure_full_average"       => {
      :counter_key           => "io_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "sys_load_average"               => {
      :counter_key           => "sys_load_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "number",
      :capture_interval_name => "realtime"
    },
    "memory_available_average"       => {
      :counter_key           => "memory_available_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "megabytes",
      :capture_interval_name => "realtime"
    },
    "mem_swapped_absolute_average"   => {
      :counter_key           => "mem_swapped_absolute_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "megabytes",
      :capture_interval_name => "realtime"
    },
    "mem_swaptotal_absolute_average" => {
      :counter_key           => "mem_swaptotal_absolute_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "megabytes",
      :capture_interval_name => "realtime"
    },
    "cpu_iowait_rate_average"        => {
      :counter_key           => "cpu_iowait_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    }
  }.freeze
  def perf_capture_data(start_time, end_time)
    counter_id_ts = {}
    response = fetch_rrd_data
    if response.nil?
      _log.warn("the response frmo rrd is nil")
      response = []
    end
    response.each do |field|
      next unless field.kind_of?(Hash)

      timestamp = numeric(field["time"])

      next unless timestamp&.positive?

      ts = Time.at(timestamp).utc
      next if ts < start_time || ts > end_time

      ts = ts.iso8601
      rrd_field(field).compact.each do |counter_key, value|
        counter_id_ts[counter_key] ||= {}
        counter_id_ts[counter_key][ts] = value.round(4)
      end
    end
    [COUNTERS, counter_id_ts]
  end

  private

  def rrd_field(field)
    {
      "cpu_usage_rate_average"         => percent(field["cpu"]),

      "mem_usage_absolute_average"     => memory_percent_for_target(field),

      "disk_usage_rate_average"        => sum_kb(field["diskread"], field["diskwrite"]),
      "disk_read_usage_rate_average"   => kb(field["diskread"]),
      "disk_write_usage_rate_average"  => kb(field["diskwrite"]),

      "net_usage_rate_average"         => sum_kb(field["netin"], field["netout"]),
      "net_in_usage_rate_average"      => kb(field["netin"]),
      "net_out_usage_rate_average"     => kb(field["netout"]),

      "cpu_pressure_some_average"      => numeric(field["pressurecpusome"]),
      "cpu_pressure_full_average"      => numeric(field["pressurecpufull"]),
      "memory_pressure_some_average"   => numeric(field["pressurememorysome"]),
      "memory_pressure_full_average"   => numeric(field["pressurememoryfull"]),
      "io_pressure_some_average"       => numeric(field["pressureiosome"]),
      "io_pressure_full_average"       => numeric(field["pressureiofull"]),

      "memory_available_average"       => mb(field["memavailable"]),
      "sys_load_average"               => numeric(field["loadavg"]),
      "mem_swapped_absolute_average"   => mb(field["swapused"]),
      "mem_swaptotal_absolute_average" => mb(field["swaptotal"]),
      "cpu_iowait_rate_average"        => percent(field["iowait"])
    }
  end

  def numeric(value)
    Float(value) if value.present?
  rescue ArgumentError, TypeError
    nil
  end

  def memory_percent_for_target(field)
    case @perf_target
    when ManageIQ::Providers::Proxmox::InfraManager::Host
      memory_percent(field["memused"], field["memtotal"])
    when ManageIQ::Providers::Proxmox::InfraManager::Vm
      memory_percent(field["mem"], field["maxmem"])
    else
      raise ArgumentError, "Unsupported metrics target: #{@perf_target.class}"
    end
  end

  def percent(value)
    value = numeric(value)
    value * 100.0 if value
  end

  def kb(value)
    value = numeric(value)
    value / 1024.0 if value
  end

  def mb(value)
    value = numeric(value)
    value / (1024.0 * 1024.0) if value
  end

  def sum_kb(value1, value2)
    value1 = numeric(value1)
    value2 = numeric(value2)

    return if value1.nil? && value2.nil?

    ((value1 || 0) + (value2 || 0)) / 1024.0
  end

  def memory_percent(used, total)
    used = numeric(used)
    total = numeric(total)

    return if used.nil? || total.nil? || !total.positive?

    used / total * 100.0
  end
end
