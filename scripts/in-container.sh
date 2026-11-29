#!/bin/sh
# usage: in-container.sh compile SLUG | verify SLUG
# compile: lint and compile /Submission.lean, writing only /out/GolfSubmission.olean.
# verify: in a fresh container, lint again, compile the trusted reference, check
# /certificate/GolfSubmission.olean and replay it. Prints the verdict line.
set -eu

stage=$1
slug=$2
case $stage in
  compile|verify) ;;
  *) echo "unknown stage $stage" >&2; exit 2 ;;
esac
cmp /source/lean-toolchain /opt/lean-golf/lean-toolchain
cmp /source/lake-manifest.json /opt/lean-golf/lake-manifest.json
mkdir /work/home /work/project
export HOME=/work/home
cp -R /source/. /work/project/
cd /work/project
mkdir .lake
ln -s /opt/lean-golf/.lake/packages .lake/packages
lake build golfcheck >&2
if [ "$stage" = compile ]; then
  exec lake exe golfcheck --compile-only "theorems/$slug" /Submission.lean /out/GolfSubmission.olean
fi
export LEAN_GOLF_RECORD_REPLAY=1
exec lake exe golfcheck --verify-compiled "theorems/$slug" /Submission.lean /certificate/GolfSubmission.olean
