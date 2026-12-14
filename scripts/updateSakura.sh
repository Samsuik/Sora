#!/usr/bin/env bash

rt=`pwd`
branch="$1"

server="$rt/sora-server/"
update="$rt/.update"
upstream="$update/sakura"

if [ "$branch" = "" ]; then
  echo "Missing branch"
  exit 0
fi

backup_patch() {
  local path=$1
  local name=$2

  for patch in "$path"/features/*"$name".patch; do
    if [ -f "$patch" ]; then
      echo $patch
      cp "$patch" "$update/$name.patch"
    fi
  done
}

mkdir -p "$update"
backup_patch "$server/minecraft-patches" "Purpur-Sora-fixes"
backup_patch "$server/paper-patches" "hiding-excep"

cp "$server/src/main/java/me/samsuik/sakura/configuration/SakuraVersionInformation.java" "$update/SakuraVersionInformation.java"
cd "$update" && git clone "https://github.com/samsuik/sakura" -b "$branch"

update_files() {
  local dir=$1
  local name=$2
  local dest="$rt/sora-$dir/$name"

  echo "upd $dest"
  rm -r "$dest"
  cp -r "$upstream/sakura-$dir/$name" "$dest"
}

update_files "api" "paper-patches"
update_files "server" "minecraft-patches"
update_files "server" "paper-patches"

update_files "api" "src/main"
update_files "server" "src/main"

cp "$update/SakuraVersionInformation.java" "$server/src/main/java/me/samsuik/sakura/configuration/SakuraVersionInformation.java"
cp "$update/Purpur-Sora-fixes.patch" "$server/minecraft-patches/features/1000-update.patch"
cp "$update/hiding-excep.patch" "$server/paper-patches/features/1000-update.patch"

rm -rf "$update"
