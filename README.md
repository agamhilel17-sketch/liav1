import streamlit as st
import yfinance as yf
import time

# עיצוב דף האפליקציה
st.set_page_config(page_title="StockLive", page_icon="📈")

# עיצוב כותרת וסטייל
st.markdown("""
    <style>
    .main { text-align: right; direction: rtl; }
    .stMetric { background-color: #f0f2f6; padding: 15px; border-radius: 15px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
    </style>
    """, unsafe_allow_html=True)

st.title("📈 StockLive Terminal")

# תיבת חיפוש וכפתור
symbol_input = st.text_input("הכנס סימבול למעקב (למשל NVDA):", "TSLA")
search_button = st.button("חפש")

# משתנה לשמירת המניה בזיכרון של הדף
if "current_symbol" not in st.session_state:
    st.session_state.current_symbol = "TSLA"

if search_button:
    st.session_state.current_symbol = symbol_input

# בדיקת ליאן
if st.session_state.current_symbol.lower() in ["ליאן", "lian"]:
    st.balloons() # חגיגה על המסך
    st.success("מצאת את קוד הקסם!")
    st.metric(label="שם", value="ליאן")
    st.metric(label="מספר מזל", value="3")
else:
    # יצירת אזור עדכון למחיר
    placeholder = st.empty()
    
    # לולאת עדכון (Streamlit מרענן את הדף לבד)
    try:
        ticker = yf.Ticker(st.session_state.current_symbol.upper())
        # שליפת נתונים מהירים
        price = ticker.fast_info['last_price']
        name = ticker.info.get('shortName') or st.session_state.current_symbol.upper()
        
        with placeholder.container():
            st.write(f"### {name}")
            st.metric(label="מחיר נוכחי (USD)", value=f"${price:.2f}")
            st.caption(f"עדכון חי: {time.strftime('%H:%M:%S')}")
        
        # רענון אוטומטי כל 10 שניות
        time.sleep(10)
        st.rerun()
        
    except:
        st.error("לא נמצא סימבול כזה. נסה שוב (למשל: AAPL)")
