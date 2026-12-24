
import os
import subprocess
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent
VENV_DIR = PROJECT_DIR / ".venv"
DBT_DIR = Path.home() / ".dbt"
PROFILES_FILE = DBT_DIR / "profiles.yml"

PROFILE_NAME = "data_warehouse"

def run(command):
    print(f"\nRunning: {' '.join(map(str, command))}")
    subprocess.check_call(command)

def main():
    # 1. Create virtual environment if it does not exist
    if not VENV_DIR.exists():
        print("Creating Python virtual environment...")
        run([sys.executable, "-m", "venv", str(VENV_DIR)])

    # 2. Find Python inside the virtual environment
    if os.name == "nt":
        python = VENV_DIR / "Scripts" / "python.exe"
    else:
        python = VENV_DIR / "bin" / "python"

    # 3. Install required dbt tools
    run([str(python), "-m", "pip", "install", "--upgrade", "pip"])
    run([
        str(python), "-m", "pip", "install",
        "dbt-core", "dbt-snowflake"
    ])

    # 4. Create .dbt directory and profiles.yml if missing
    DBT_DIR.mkdir(parents=True, exist_ok=True)

    if not PROFILES_FILE.exists():
        PROFILES_FILE.write_text("", encoding="utf-8")
        print("Created profiles.yml")

    # 5. Check whether the project profile already exists
    content = PROFILES_FILE.read_text(encoding="utf-8")

    if f"{PROFILE_NAME}:" not in content:
        profile_template = f"""
{PROFILE_NAME}:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: "{{{{ env_var('DBT_SNOWFLAKE_ACCOUNT') }}}}"
      user: "{{{{ env_var('DBT_SNOWFLAKE_USER') }}}}"
      authenticator: OAUTH_AUTHORIZATION_CODE
      role: ACCOUNTADMIN
      database: "{{{{ env_var('DBT_SNOWFLAKE_DATABASE') }}}}"
      warehouse: "{{{{ env_var('DBT_SNOWFLAKE_WAREHOUSE') }}}}"
      schema: ANALYTICS
      threads: 1
"""
        with PROFILES_FILE.open("a", encoding="utf-8") as file:
            file.write(profile_template)

        print(f"Added profile: {PROFILE_NAME}")
    else:
        print(f"Profile '{PROFILE_NAME}' already exists. No changes made.")

    print("\nSetup completed successfully!")
    print(f"Profiles file: {PROFILES_FILE}")
    print(f"Virtual environment: {VENV_DIR}")

if __name__ == "__main__":
    main()
