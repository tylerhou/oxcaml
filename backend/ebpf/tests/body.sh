#!/bin/sh
sed -n -E "/^$2:\$/,/^	exit\$/p" "$1" \
  | sed -E '1d; s/caml[A-Z][A-Za-z0-9_]*__([a-z][a-z_]*)_[0-9]+/\1/g'
