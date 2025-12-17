import webview
import os
import sys

def get_resource_path(relative_path):
    """ Get absolute path to resource, works for dev and for PyInstaller """
    try:
        # PyInstaller creates a temp folder and stores path in _MEIPASS
        base_path = sys._MEIPASS
    except Exception:
        base_path = os.path.abspath(".")

    return os.path.join(base_path, relative_path)

if __name__ == '__main__':
    # Use index.html relative to this script or embedded in executable
    html_path = get_resource_path('index.html')
    
    # Create the window
    # Note: 'url' can be a local file path
    webview.create_window('Excel Web App', url=f'file://{html_path}', width=1024, height=768)
    webview.start()
