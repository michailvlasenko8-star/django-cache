FROM python:3.10-slim

# Отключаем создание виртуального окружения Pipenv внутри контейнера
ENV PIPENV_VENV_IN_PROJECT=0
ENV PIPENV_NO_INSTALL=0
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Устанавливаем pipenv
RUN pip install --no-cache-dir pipenv

# Копируем Pipfile и Pipfile.lock (если есть)
COPY Pipfile* /app/

# Устанавливаем зависимости без создания виртуального окружения
RUN pipenv install --system --deploy

# Копируем код приложения
COPY mysite/ /app/

# Собираем статику
RUN python manage.py collectstatic --noinput

# Открываем порт
EXPOSE 8000

# Запускаем gunicorn
CMD ["gunicorn", "mysite.wsgi:application", "--bind", "0.0.0.0:8000"]