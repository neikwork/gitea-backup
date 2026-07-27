#!/bin/bash

# Имя Docker контейнера
CONTAINER_NAME="forgejo"
# Команда для выполнения бэкапа в контейнера
# forgejo если используется forgejo
# gitea если используется gitea
CONTAINER_CMD="forgejo"
# Папка для бэкапа
BACKUP_DIR="/home/adminko/git_backup"
# Время для имени файла
DATE=$(date +"%Y%m%d-%H%M%S")
# Имя файла
BACKUP_FILE_NAME="$CONTAINER_NAME-git-$DATE"
TMP_BACKUP_FILE_NAME="$CONTAINER_NAME-dump"

if ! [ -d $BACKUP_DIR/old/ ]; then
mkdir $BACKUP_DIR/old/
fi

# Перемещение бэкапов старше 4 дней
find $BACKUP_DIR -maxdepth 1 -type f -mtime +3 -exec mv {} $BACKUP_DIR/old/ \;
# Удаление бэкапов старше 5 дней из папки old
find $BACKUP_DIR/old/ -maxdepth 1 -type f -mtime +5 -exec rm {} \;

# Удаление файла из контейнера
docker exec -u git -it $CONTAINER_NAME rm /tmp/$TMP_BACKUP_FILE_NAME.zip
# Создание бэкапа внутри контейрера
docker exec -u git -it $CONTAINER_NAME $CONTAINER_CMD dump --file /tmp/$TMP_BACKUP_FILE_NAME.zip
# Копирование на хост
docker cp $CONTAINER_NAME:/tmp/$TMP_BACKUP_FILE_NAME.zip $BACKUP_DIR/$BACKUP_FILE_NAME.zip
