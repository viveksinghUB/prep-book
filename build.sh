#!/bin/sh
# Wraps app.html (the page body, also published as the claude.ai artifact) into a standalone index.html.
# Everything before the first <style> (title, meta, icon, font links) goes into <head>.
set -e
cd "$(dirname "$0")"
{
  printf '<!doctype html>\n<html lang="en">\n<head>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">\n'
  printf '<style>:root{color-scheme:light;padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}body{margin:0;font-size:14px}img{max-width:100%%}[hidden]{display:none!important}</style>\n'
  awk '/^<style>/{exit} {print}' app.html
  printf '</head>\n<body>\n'
  awk 'f||/^<style>/{f=1; print}' app.html
  printf '</body>\n</html>\n'
} > index.html
echo "Built index.html"
