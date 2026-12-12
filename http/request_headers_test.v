import http { App, Response }
import http.route
import net
import time

fn serve_app(app App) {
    app.serve() or {}
}

fn find_free_port() !u16 {
    for port in [39217, 39218, 39219, 39220] {
        mut listener := net.listen_tcp(net.AddrFamily.ip, '127.0.0.1:${port}') or { continue }
        listener.close() or {}
        return u16(port)
    }
    return error('no free port found')
}

fn connect_with_retries(port u16) !&net.TcpConn {
    for _ in 0 .. 50 {
        client := net.dial_tcp('127.0.0.1:${port}') or {
            time.sleep(50 * time.millisecond)
            continue
        }
        return client
    }
    return error('could not connect to the server on port ${port}')
}

fn test_headers_sent_by_the_client_reach_the_route() {
    port := find_free_port() or { panic(err) }
    app := http.create_app(
        port: port
        routes: [
            route.get(path: '/', callback: fn (app App) !Response {
                values := app.request.headers['X-Mantis-Test'] or { ['missing'] }
                return app.response.html(content: values[0])
            })
        ]
    )

    spawn serve_app(app)

    mut client := connect_with_retries(port) or { panic(err) }
    client.write_string('GET / HTTP/1.1\r\nHost: 127.0.0.1\r\nX-Mantis-Test: hello\r\n\r\n') or {
        panic(err)
    }
    mut response := ''
    mut buffer := []u8{len: 4096}
    for {
        read := client.read(mut buffer) or { break }
        if read <= 0 {
            break
        }
        response += buffer[..read].bytestr()
    }
    client.close() or {}

    assert response.contains('hello')
}
