module ManageIQ::Providers::Proxmox::BaseMetricsCapture
  extend ActiveSupport::Concern

  def perf_collect_metrics(interval_name, start_time = nil, end_time = nil)
    log_header = "[#{interval_name}] for: [#{target.class.name}], [#{target.id}], [#{target.name}]"

    capture_targets = targets
    end_time ||= Time.current
    end_time = end_time.utc
    start_time ||= end_time - 1.hour
    start_time = start_time.getutc.beginning_of_minute

    _log.debug("#{log_header} start_time: #{start_time}, end_time: #{end_time}")

    begin
      counters_by_id = {}
      values_by_id = {}
      capture_targets.each do |capture_target|
        @perf_target = capture_target
        counters, counter_id_ts = perf_capture_data(start_time, end_time)
        counter_values_by_ts = {}
        counter_id_ts.each do |counter_key, counter_value_ts|
          counter_value_ts.each do |timestamp, value|
            counter_values_by_ts[timestamp] ||= {}
            counter_values_by_ts[timestamp][counter_key] = value
          end
        end
        counters_by_id[capture_target.ems_ref] = counters
        values_by_id[capture_target.ems_ref] = counter_values_by_ts
      end
      [counters_by_id, values_by_id]
    rescue StandardError => err
      _log.error("#{log_header} Unhandled exception during perf data collection: [#{err}], class: [#{err.class}]")
      _log.error("#{log_header}   Timings at time of error: #{Benchmark.current_realtime.inspect}")
      _log.log_backtrace(err)
      raise
    ensure
      @perf_target = nil
    end
  end

  def fetch_rrd_data
    path = case @perf_target
      when ManageIQ::Providers::Proxmox::InfraManager::Vm
       raise "VM has no ems_ref" if @perf_target.ems_ref.blank?
       raise "VM has no host" if @perf_target.host.nil?
       raise "Host has no ems_ref" if @perf_target.host.ems_ref.blank?

       @perf_target.vm_path
      when ManageIQ::Providers::Proxmox::InfraManager::Host
        raise "Host has no ems_ref" if @perf_target.ems_ref.blank?
          "/nodes/#{@perf_target.ems_ref}"
        else
          raise ArgumentError, "Unsupported target type: #{@perf_target.class}"
        end
    ems = @perf_target.ext_management_system
    raise "Target has no EMS" if ems.nil?

    ems.with_provider_connection do |connection|
      connection.request(:get, "#{path}/rrddata", {:timeframe => "hour", :cf => "AVERAGE"})
    end
  end
end
