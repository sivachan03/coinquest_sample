from .base import *

DEBUG = True
ALLOWED_HOSTS = ['localhost', '127.0.0.1']

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': 'coinquest_db',
        'USER': 'postgres',
        'PASSWORD': 'postgres',   # from .env once we wire python-decouple
        'HOST': 'localhost',
        'PORT': '5432',
    }
}