#!/bin/sh
set -eu

# Run from any swarm manager, once, after the mongo stack is up.
# Initiates rs0 across mongo1/2/3 using their overlay-network service names.

CID="$(docker ps -q -f name=mongo_mongo1.1)"

ALREADY_INIT="$(docker exec "$CID" mongosh --quiet --eval \
  'try { rs.status().ok } catch (e) { 0 }')"

if [ "$ALREADY_INIT" = "1" ]; then
  echo "replica set already initiated"
  exit 0
fi

docker exec "$CID" mongosh --quiet --eval '
rs.initiate({
  _id: "rs0",
  members: [
    { _id: 0, host: "mongo_mongo1:27017" },
    { _id: 1, host: "mongo_mongo2:27017" },
    { _id: 2, host: "mongo_mongo3:27017" }
  ]
})
'
