FROM ghcr.io/ecomposer/mongo:latest

LABEL maintainer="Mahmoud Zalt <mahmoud@zalt.me>"

# Internal-auth keyfile for the (single-node) replica set.
# Baked into the image so permissions are correct — bind-mounts on macOS
# break the 600 perms that mongod requires for a keyFile.
COPY mongo-keyfile /etc/mongo-keyfile
RUN chmod 600 /etc/mongo-keyfile && chown mongodb:mongodb /etc/mongo-keyfile

VOLUME /data/db /data/configdb

# Run as a single-node replica set so Prisma transactions work.
CMD ["mongod", "--auth", "--replSet", "rs0", "--keyFile", "/etc/mongo-keyfile", "--bind_ip_all"]

EXPOSE 27017
