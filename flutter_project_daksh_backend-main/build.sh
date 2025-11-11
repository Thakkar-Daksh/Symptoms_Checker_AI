#!/usr/bin/env bash
# exit on error
set -o errexit

# Upgrade pip and install wheel
pip install --upgrade pip setuptools wheel

# Install dependencies with pre-built wheels only (no source builds)
pip install -r requirements.txt --prefer-binary
