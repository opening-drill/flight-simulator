# Stage 1: Build stage
FROM python:3.11-slim AS builder

WORKDIR /app

# עדכון חבילות מערכת והתקנת כלי בנייה בסיסיים במידת הצורך
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# העתקת קובץ הדרישות והתקנת הספריות (רק redis במקרה שלנו) לתיקייה מקומית
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt


# Stage 2: Runtime stage
FROM python:3.11-slim AS runner

WORKDIR /app

# אבטחה: יצירת משתמש מערכת מוגבל (לא Root) והגדרת הרשאות לתיקיית העבודה
RUN useradd -u 8888 appuser && chown -R appuser:appuser /app
USER appuser

# העתקת הספריות שהותקנו בשלב הקודם מהאימג' הזמני
COPY --from=builder --chown=appuser:appuser /root/.local /home/appuser/.local
# העתקת קוד המקור של האפליקציה (הודות ל-dockerignore, קבצי זבל לא ייכנסו)
COPY --chown=appuser:appuser . .

# הגדרת משתני סביבה חיוניים לפייתון בתוך קונטיינר
ENV PATH=/home/appuser/.local/bin:$PATH
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# פקודת ההרצה (הנחת היסוד היא שקובץ הריצה הראשי שלך נקרא main.py)
CMD ["python", "main.py"]