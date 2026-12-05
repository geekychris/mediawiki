FROM mariadb

ADD ./config.sql /docker-entrypoint-initdb/config.sql

# MYSQL_ROOT_PASSWORD must be supplied at run time (k8s Secret / docker -e); never bake it in.
ENV MYSQL_DATABASE=wikidatabase

EXPOSE 3306
