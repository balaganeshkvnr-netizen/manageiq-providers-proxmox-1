class ManageIQ::Providers::Proxmox::InfraManager::MetricsCapture < ManageIQ::Providers::InfraManager::MetricsCapture
  include ManageIQ::Providers::Proxmox::BaseMetricsCapture

  COUNTERS = {
    "cpu_usage_rate_average"       => {
      :counter_key           => "cpu_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "mem_usage_absolute_average"   => {
      :counter_key           => "mem_usage_absolute_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "megabytes",
      :capture_interval_name => "realtime"
    },
    "disk_usage_rate_average"      => {
      :counter_key           => "disk_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "net_usage_rate_average"       => {
      :counter_key           => "net_usage_rate_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "kilobytespersecond",
      :capture_interval_name => "realtime"
    },
    "cpu_pressure_some_average"    => {
      :counter_key           => "cpu_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "cpu_pressure_full_average"    => {
      :counter_key           => "cpu_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "memory_pressure_some_average" => {
      :counter_key           => "memory_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "memory_pressure_full_average" => {
      :counter_key           => "memory_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "io_pressure_some_average"     => {
      :counter_key           => "io_pressure_some_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "io_pressure_full_average"     => {
      :counter_key           => "io_pressure_full_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "percent",
      :capture_interval_name => "realtime"
    },
    "mem_swapped_absolute_average" => {
      :counter_key           => "mem_swapped_absolute_average",
      :instance              => "",
      :capture_interval      => "60",
      :precision             => 1,
      :rollup                => "average",
      :unit_key              => "megabytes",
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

      next if timestamp.nil?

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
      "cpu_usage_rate_average"       => numeric(field["cpu"])&.*(100.0),
      "mem_usage_absolute_average"   => memory_absolute_for_target(field),
      "disk_usage_rate_average"      => (diskread = numeric(field["diskread"])
                                         diskwrite = numeric(field["diskwrite"])
                                         ((diskread || 0) + (diskwrite || 0)) / 1024.0 if diskread || diskwrite),
      "net_usage_rate_average"       => (netin = numeric(field["netin"])
                                         netout = numeric(field["netout"])
                                         ((netin || 0) + (netout || 0)) / 1024.0 if netin || netout),
      "cpu_pressure_some_average"    => numeric(field["pressurecpusome"]),
      "cpu_pressure_full_average"    => numeric(field["pressurecpufull"]),
      "memory_pressure_some_average" => numeric(field["pressurememorysome"]),
      "memory_pressure_full_average" => numeric(field["pressurememoryfull"]),
      "io_pressure_some_average"     => numeric(field["pressureiosome"]),
      "io_pressure_full_average"     => numeric(field["pressureiofull"]),
      "mem_swapped_absolute_average" => numeric(field["swapused"])&./(1024.0 * 1024.0)
    }
  end

  def numeric(value)
    Float(value) if value.present?
  rescue ArgumentError, TypeError
    nil
  end

  def memory_absolute_for_target(field)
    used = case @perf_target
           when ManageIQ::Providers::Proxmox::InfraManager::Host
             numeric(field["memused"])
           when ManageIQ::Providers::Proxmox::InfraManager::Vm
             numeric(field["mem"])
           else
             raise ArgumentError, "Unsupported metrics target: #{@perf_target.class}"
           end
    used&./(1024 * 1024)
  end
end
