import yfinance as yf
import time
import threading
from IPython.display import display, clear_output, HTML
import ipywidgets as widgets

# משתנה גלובלי למצב האפליקציה
state = {'symbol': 'TSLA', 'name': 'Tesla, Inc.', 'price': 'Loading...', 'last_update': '', 'special': False}

def get_data(symbol):
    # בדיקת ליאן
    if symbol.lower() in ['ליאן', 'lian']:
        return "ליאן", "3", True
        
    try:
        t = yf.Ticker(symbol.upper())
        
        # שימוש ב-fast_info לשליפת המחיר הכי עדכני שיש בשרת כרגע
        price = t.fast_info['last_price']
        
        # אם המחיר לא זמין ב-fast_info, ננסה היסטוריה של דקה אחרונה
        if price is None or price == 0:
            df = t.history(period="1d", interval="1m")
            price = df['Close'].iloc[-1]
            
        name = t.info.get('shortName') or t.info.get('longName') or symbol.upper()
        return name, f"${price:.2f}", False
    except Exception as e:
        return "Not Found", "N/A", False

# יצירת הממשק
input_text = widgets.Text(placeholder='הכנס סימבול...', description='חיפוש:')
search_button = widgets.Button(description='חפש', button_style='primary')
output_area = widgets.Output()

def update_display():
    with output_area:
        clear_output(wait=True)
        card_color = "#9b59b6" if state['special'] else "#2c3e50"
        
        html = f"""
        <style>
            .app-card {{
                font-family: 'Segoe UI', sans-serif; background: white; border-radius: 20px;
                padding: 30px; width: 300px; text-align: center;
                box-shadow: 0 10px 25px rgba(0,0,0,0.15); border-top: 10px solid {card_color};
                margin: 10px auto; direction: rtl;
            }}
            .name {{ color: #7f8c8d; font-size: 16px; font-weight: bold; margin-bottom: 10px; }}
            .price {{ font-size: 50px; font-weight: bold; color: #2c3e50; }}
            .status {{ font-size: 10px; color: #27ae60; margin-bottom: 5px; font-weight: bold; }}
            .ts {{ font-size: 11px; color: #bdc3c7; margin-top: 15px; border-top: 1px solid #eee; padding-top: 10px; }}
        </style>
        <div class="app-card">
            <div class="status">● LIVE DATA</div>
            <div class="name">{state['name']}</div>
            <div class="price">{state['price']}</div>
            <div class="ts">עדכון אחרון: {state['last_update']}</div>
        </div>
        """
        display(HTML(html))

def on_search_clicked(b):
    if input_text.value:
        state['symbol'] = input_text.value
        name, price, is_special = get_data(state['symbol'])
        state['name'], state['price'], state['special'] = name, price, is_special
        state['last_update'] = time.strftime("%H:%M:%S")
        update_display()

search_button.on_click(on_search_clicked)

def auto_update_loop():
    while True:
        if not state['special']:
            name, price, is_special = get_data(state['symbol'])
            state['name'], state['price'], state['special'] = name, price, is_special
            state['last_update'] = time.strftime("%H:%M:%S")
            update_display()
        time.sleep(10)

display(widgets.HBox([input_text, search_button]))
display(output_area)

thread = threading.Thread(target=auto_update_loop, daemon=True)
thread.start()

