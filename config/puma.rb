threads ENV.fetch("RAILS_MAX_THREADS", 3)

port ENV.fetch("PORT", 3000)

plugin :tmp_restart

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
