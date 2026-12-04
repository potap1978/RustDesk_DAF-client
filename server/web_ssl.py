import http.server
import os
import ssl
import socketserver
import threading

os.chdir("/opt/rustdesk/www")

CTX = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
CTX.load_cert_chain("/opt/rustdesk/ssl/cert.pem", "/opt/rustdesk/ssl/key.pem")

HANDSHAKE_TIMEOUT = 15
SOCKET_TIMEOUT = 30


class Handler(http.server.SimpleHTTPRequestHandler):
    timeout = SOCKET_TIMEOUT

    def log_message(self, format, *args):
        pass


class ThreadedSSLServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True
    request_queue_size = 128

    def process_request(self, request, client_address):
        t = threading.Thread(
            target=self._ssl_worker,
            args=(request, client_address),
        )
        t.daemon = True
        t.start()

    def _ssl_worker(self, request, client_address):
        try:
            request.settimeout(HANDSHAKE_TIMEOUT)
            wrapped = CTX.wrap_socket(request, server_side=True)
            wrapped.settimeout(SOCKET_TIMEOUT)
        except Exception:
            self.shutdown_request(request)
            return
        self.process_request_thread(wrapped, client_address)


httpd = ThreadedSSLServer(("0.0.0.0", 443), Handler)
httpd.serve_forever()

