from flask import Flask
# Windows 环境下无需额外配置 host，默认 localhost 即可访问
app = Flask(__name__)
@app.route('/')
def hello_windows_jenkins():
    return 'Hello, Windows Jenkins!'  # 自定义返回内容，便于验证
if __name__ == '__main__':
    app.run(port=5000, debug=False)  # 固定端口 5000，关闭 debug 模式