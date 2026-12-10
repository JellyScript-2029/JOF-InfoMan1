# INFOMAN1 Week 18 — Setup, Smoke Test & Restore Guide

## Environment Variables (Names Only — No Secret Values)
Configure these environment variables before starting the application or scripts:
* `DB_URL`
* `DB_USERNAME`
* `DB_PASSWORD`

## 1. Clean Database Reconstruction
1. Connect to MySQL as an administrator (`root`) in a local test environment and create a fresh target database:
   ```sql
   DROP DATABASE IF EXISTS petclinic_capstone_restore_check;
   CREATE DATABASE petclinic_capstone_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;