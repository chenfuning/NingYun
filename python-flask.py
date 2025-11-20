"""
Python + Flask 服务端示例
需要安装依赖：pip install flask flask-cors
"""

from flask import Flask, request, jsonify, send_file, send_from_directory
from flask_cors import CORS
import os
import uuid
from datetime import datetime
from werkzeug.utils import secure_filename

app = Flask(__name__)
CORS(app)  # 启用CORS

# 配置
UPLOAD_FOLDER = '/usr/local/easydowload'
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB
ALLOWED_EXTENSIONS = set()  # 空集合表示允许所有文件类型

# 确保上传目录存在
if not os.path.exists(UPLOAD_FOLDER):
    try:
        os.makedirs(UPLOAD_FOLDER, mode=0o755)
        print(f'目录已创建: {UPLOAD_FOLDER}')
    except PermissionError:
        print(f'创建目录失败: 权限不足')
        print(f'请手动创建目录并设置权限: sudo mkdir -p {UPLOAD_FOLDER} && sudo chmod 755 {UPLOAD_FOLDER}')
        exit(1)
    except Exception as e:
        print(f'创建目录失败: {str(e)}')
        exit(1)

# 检查目录权限
if not os.access(UPLOAD_FOLDER, os.R_OK | os.W_OK):
    print(f'目录权限不足: {UPLOAD_FOLDER}')
    print(f'请设置目录权限: sudo chmod 755 {UPLOAD_FOLDER}')
    print(f'请设置目录所有者: sudo chown -R <运行用户>:<组> {UPLOAD_FOLDER}')
else:
    print(f'目录权限检查通过: {UPLOAD_FOLDER}')

app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['MAX_CONTENT_LENGTH'] = MAX_FILE_SIZE


def allowed_file(filename):
    """检查文件扩展名是否允许"""
    if not ALLOWED_EXTENSIONS:
        return True
    return '.' in filename and \
           filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


@app.route('/api/upload', methods=['POST'])
def upload_file():
    """文件上传接口"""
    try:
        if 'file' not in request.files:
            return jsonify({
                'success': False,
                'message': '没有上传文件'
            }), 400

        file = request.files['file']
        if file.filename == '':
            return jsonify({
                'success': False,
                'message': '文件名为空'
            }), 400

        if file and allowed_file(file.filename):
            # 生成唯一文件名
            original_filename = secure_filename(file.filename)
            file_ext = os.path.splitext(original_filename)[1]
            unique_filename = f"{uuid.uuid4().hex}{file_ext}"
            
            # 保存文件
            file_path = os.path.join(app.config['UPLOAD_FOLDER'], unique_filename)
            file.save(file_path)
            
            # 获取文件信息
            file_size = os.path.getsize(file_path)
            
            return jsonify({
                'success': True,
                'message': '上传成功',
                'data': {
                    'filename': unique_filename,
                    'originalname': original_filename,
                    'mimetype': file.content_type,
                    'size': file_size,
                    'path': f'/api/download/{unique_filename}'
                }
            })
        else:
            return jsonify({
                'success': False,
                'message': '不允许的文件类型'
            }), 400

    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'上传失败: {str(e)}'
        }), 500


@app.route('/api/download/<filename>', methods=['GET'])
def download_file(filename):
    """文件下载接口"""
    try:
        file_path = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        
        if not os.path.exists(file_path):
            return jsonify({
                'success': False,
                'message': '文件不存在'
            }), 404

        return send_file(
            file_path,
            as_attachment=True,
            download_name=filename
        )
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'下载失败: {str(e)}'
        }), 500


@app.route('/api/files', methods=['GET'])
def list_files():
    """获取文件列表接口"""
    try:
        files = []
        for filename in os.listdir(app.config['UPLOAD_FOLDER']):
            file_path = os.path.join(app.config['UPLOAD_FOLDER'], filename)
            if os.path.isfile(file_path):
                file_stat = os.stat(file_path)
                files.append({
                    'filename': filename,
                    'size': file_stat.st_size,
                    'uploadTime': datetime.fromtimestamp(file_stat.st_mtime).isoformat(),
                    'downloadUrl': f'/api/download/{filename}'
                })
        
        return jsonify({
            'success': True,
            'data': files
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'获取文件列表失败: {str(e)}'
        }), 500


@app.route('/api/files/<filename>', methods=['DELETE'])
def delete_file(filename):
    """删除文件接口"""
    try:
        file_path = os.path.join(app.config['UPLOAD_FOLDER'], filename)
        
        if not os.path.exists(file_path):
            return jsonify({
                'success': False,
                'message': '文件不存在'
            }), 404

        os.remove(file_path)
        return jsonify({
            'success': True,
            'message': '删除成功'
        })
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'删除失败: {str(e)}'
        }), 500


if __name__ == '__main__':
    print(f'服务器运行在 http://localhost:5000')
    print(f'上传目录: {os.path.abspath(UPLOAD_FOLDER)}')
    app.run(debug=True, host='0.0.0.0', port=5000)

