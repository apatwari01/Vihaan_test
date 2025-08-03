from http.server import HTTPServer, BaseHTTPRequestHandler
import os

class HelloHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-type', 'text/html')
        self.end_headers()
        self.wfile.write(b'''
        <html>
            <head>
                <title>Hello World Test Container</title>
                <style>
                    body {
                        font-family: Arial, sans-serif;
                        display: flex;
                        justify-content: center;
                        align-items: center;
                        height: 100vh;
                        margin: 0;
                        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                        color: white;
                    }
                    .container {
                        text-align: center;
                        padding: 2rem;
                        background: rgba(255, 255, 255, 0.1);
                        border-radius: 10px;
                        backdrop-filter: blur(10px);
                    }
                    h1 {
                        font-size: 3rem;
                        margin-bottom: 1rem;
                    }
                    p {
                        font-size: 1.2rem;
                    }
                </style>
            </head>
            <body>
                <div class="container">
                    <h1>Hello World!</h1>
                    <p>This is a test container running on Railway</p>
                    <p>Container is working successfully!</p>
                </div>
            </body>
        </html>
        ''')

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 8080))
    server = HTTPServer(('', port), HelloHandler)
    print(f'Server running on port {port}')
    server.serve_forever()