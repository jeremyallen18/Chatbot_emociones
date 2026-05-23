from pydantic_settings import BaseSettings, SettingsConfigDict


class Configuracion(BaseSettings):
    """Configuración global de la aplicación cargada desde .env."""

    DATABASE_URL: str = "mysql+pymysql://root:root@localhost:3306/safemind"

    SECRET_KEY: str = "clave-secreta-de-desarrollo"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    OPENROUTER_API_KEY: str = ""
    OPENROUTER_MODEL: str = "openai/gpt-4o-mini"
    OPENROUTER_URL: str = "https://openrouter.ai/api/v1/chat/completions"

    APP_NAME: str = "SafeMind AI"
    APP_ENV: str = "desarrollo"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


configuracion = Configuracion()
