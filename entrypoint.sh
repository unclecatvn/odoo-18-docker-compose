#!/bin/bash

set -e

# set the postgres database host, port, user and password according to the environment
# and pass them as arguments to the odoo process if not present in the config file

# install python packages
# pip3 install pip --upgrade                # may cause errors
pip3 install --break-system-packages --ignore-installed typing_extensions -r /etc/odoo/requirements.txt

# sed -i 's|raise werkzeug.exceptions.BadRequest(msg)|self.jsonrequest = {}|g' /usr/lib/python3/dist-packages/odoo/http.py

# Install logrotate if not already installed
if ! dpkg -l | grep -q logrotate; then
    DEBIAN_FRONTEND=noninteractive apt-get update && \
    apt-get install -y --no-install-recommends logrotate && \
    apt-get clean && rm -rf /var/lib/apt/lists/*
fi

# Copy logrotate config
cp /etc/odoo/logrotate /etc/logrotate.d/odoo

# Start cron daemon (required for logrotate)
cron

# Build database arguments from environment variables
DB_ARGS=()
# Support both DB_HOST and HOST for backward compatibility
if [ -n "$DB_HOST" ]; then
    DB_ARGS+=("--db_host=$DB_HOST")
elif [ -n "$HOST" ]; then
    DB_ARGS+=("--db_host=$HOST")
fi
# Support both DB_PORT and PORT for backward compatibility
if [ -n "$DB_PORT" ]; then
    DB_ARGS+=("--db_port=$DB_PORT")
elif [ -n "$PORT" ]; then
    DB_ARGS+=("--db_port=$PORT")
else
    DB_ARGS+=("--db_port=5432")
fi
# Support both DB_USER and USER for backward compatibility
if [ -n "$DB_USER" ]; then
    DB_ARGS+=("--db_user=$DB_USER")
elif [ -n "$USER" ]; then
    DB_ARGS+=("--db_user=$USER")
fi
# Support both DB_PASSWORD and PASSWORD for backward compatibility
if [ -n "$DB_PASSWORD" ]; then
    DB_ARGS+=("--db_password=$DB_PASSWORD")
elif [ -n "$PASSWORD" ]; then
    DB_ARGS+=("--db_password=$PASSWORD")
fi
# Support DB_NAME for database name
if [ -n "$DB_NAME" ]; then
    DB_ARGS+=("--database=$DB_NAME")
fi

case "$1" in
    -- | odoo)
        shift
        exec odoo "$@" "${DB_ARGS[@]}"
        ;;
    -*)
        exec odoo "$@" "${DB_ARGS[@]}"
        ;;
    *)
        exec "$@"
esac

exit 1