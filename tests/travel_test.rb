require 'minitest/autorun'
require 'tmpdir'
require 'timeout'
EPICMAP_TEST = true unless defined?(EPICMAP_TEST)
load File.expand_path('../scripts/epicmap.lic', __dir__)

class TravelTest < Minitest::Test
  def setup
    @tmp = Dir.mktmpdir('epicmap-travel-')
    File.write(File.join(@tmp, 'index.html'), 'Map')
    socket = TCPServer.new('127.0.0.1', 0)
    @port = socket.addr[1]; socket.close
    @server = EpicMap::Server.new(@tmp, @tmp, @port, 'Alice', room_validator: ->(id) { [123, 456].include?(id) })
    @alice = EpicMap::Tracker.new(@tmp, 'Alice'); @bob = EpicMap::Tracker.new(@tmp, 'Bob')
    room = Struct.new(:id, :title).new(123, ['Test room'])
    [@alice, @bob].each { |tracker| tracker.update(room, true) }
    assert @server.start
    _, data = http('GET', '/api/pos')
    @token = JSON.parse(data)['travelToken']
  end

  def teardown
    @worker&.kill; @worker&.join
    @server.stop
    FileUtils.remove_entry(@tmp)
  end

  def http(method, path, payload = nil, extra = {})
    body = payload.nil? ? '' : JSON.generate(payload)
    headers = { 'Host' => "localhost:#{@port}", 'Origin' => "http://localhost:#{@port}",
                'Content-Type' => 'application/json', 'Content-Length' => body.bytesize.to_s,
                'X-EpicMap-Token' => @token.to_s }.merge(extra)
    client = TCPSocket.new('127.0.0.1', @port)
    client.write("#{method} #{path} HTTP/1.1\r\n" + headers.map { |k, v| "#{k}: #{v}\r\n" }.join + "\r\n" + body)
    response = Timeout.timeout(5) { client.read }
    head, result = response.split("\r\n\r\n", 2)
    [head.split[1].to_i, result]
  ensure
    client&.close
  end

  def work(&handler)
    @worker = Thread.new do
      loop do
        [@alice, @bob].each { |tracker| tracker.process_travel { |id| handler.call(tracker, id) } }
        sleep 0.01
      end
    end
  end

  def test_routes_only_to_selected_character_and_acknowledges_start
    calls = Queue.new
    work { |tracker, id| calls << [tracker, id]; { 'ok' => true } }
    code, body = http('POST', '/api/go2', { 'room' => 456, 'character' => 'Bob' })
    assert_equal 200, code
    assert_equal true, JSON.parse(body)['ok']
    assert_equal [@bob, 456], calls.pop
    assert calls.empty?
    assert_empty Dir.children(@tmp).grep(/\Ago2_.+\.json\z/)
    assert_empty Dir.children(@tmp).grep(/\Aresult_.+\.json\z/)
  end

  def test_rejects_external_origins_hosts_tokens_and_get_requests
    payload = { 'room' => 456, 'character' => 'Bob' }
    assert_equal 403, http('POST', '/api/go2', payload, 'Origin' => 'https://other.example')[0]
    assert_equal 403, http('POST', '/api/go2', payload, 'Host' => 'other.example')[0]
    assert_equal 403, http('POST', '/api/go2', payload, 'X-EpicMap-Token' => 'wrong')[0]
    assert_equal 405, http('GET', '/api/go2')[0]
    assert_equal 400, http('POST', '/api/go2', payload, 'Content-Type' => 'text/plain')[0]
    assert_empty Dir.children(@tmp).grep(/\Ago2_.+\.json\z/)
  end

  def test_rejects_arbitrary_commands_unknown_rooms_offline_and_old_trackers
    ['456;kill all', 999, -1, 456.0, nil].each do |id|
      assert_equal 400, http('POST', '/api/go2', { 'room' => id, 'character' => 'Bob' })[0]
    end
    assert_equal 409, http('POST', '/api/go2', { 'room' => 456, 'character' => 'Missing' })[0]
    data = JSON.parse(File.read(@bob.file)); data.delete('session'); File.write(@bob.file, JSON.generate(data))
    code, body = http('POST', '/api/go2', { 'room' => 456, 'character' => 'Bob' })
    assert_equal 409, code
    assert_match(/Restart/, JSON.parse(body)['error'])
  end

  def test_worker_reports_busy_without_starting_a_second_trip
    work { |_tracker, _id| { 'ok' => false, 'error' => 'go2 is already running' } }
    code, body = http('POST', '/api/go2', { 'room' => 456, 'character' => 'Bob' })
    assert_equal 409, code
    assert_match(/already running/, JSON.parse(body)['error'])
  end

  def test_expired_command_never_calls_the_game_runner
    request = { 'request' => 'a' * 32, 'session' => @bob.session, 'room' => 456, 'ts' => Time.now.to_f - 20 }
    File.write(File.join(@tmp, "go2_#{@bob.session}.json"), JSON.generate(request))
    called = false
    @bob.process_travel { called = true; { 'ok' => true } }
    refute called
    result = JSON.parse(File.read(File.join(@tmp, "result_#{'a' * 32}.json")))
    assert_equal false, result['ok']
  end

  def test_game_runner_starts_only_go2_with_numeric_argument_and_preserves_active_trip
    room_api = Object.new
    def room_api.[](id); id == 456; end
    script_api = Class.new do
      class << self
        attr_accessor :busy, :calls
        def running?(name); busy; end
        def start(name, args); calls << [name, args]; Object.new; end
      end
    end
    script_api.calls = []; script_api.busy = false
    Object.const_set(:Room, room_api); Object.const_set(:Script, script_api)
    assert_equal true, EpicMap.start_go2(456)['ok']
    assert_equal [['go2', '456']], script_api.calls
    script_api.busy = true
    assert_equal false, EpicMap.start_go2(456)['ok']
    assert_equal false, EpicMap.start_go2('456;kill all')['ok']
    assert_equal 1, script_api.calls.length
  ensure
    Object.send(:remove_const, :Room) if Object.const_defined?(:Room)
    Object.send(:remove_const, :Script) if Object.const_defined?(:Script)
  end

  def test_duplicate_pending_request_is_rejected_without_overwriting_the_first
    entered = Queue.new; release = Queue.new
    work { |_tracker, _id| entered << true; release.pop; { 'ok' => true } }
    first = Thread.new { http('POST', '/api/go2', { 'room' => 456, 'character' => 'Bob' }) }
    Timeout.timeout(2) { entered.pop }
    second = http('POST', '/api/go2', { 'room' => 123, 'character' => 'Bob' })
    assert_equal 409, second[0]
    assert_match(/pending/, JSON.parse(second[1])['error'])
    release << true
    assert_equal 200, first.value[0]
  end
end
