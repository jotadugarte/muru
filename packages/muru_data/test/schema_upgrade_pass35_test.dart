import 'dart:io';

import 'package:drift/native.dart';
import 'package:muru_data/muru_data.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

const _schema3 = <String>[
  'CREATE TABLE "calendar_event_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "pet_id" TEXT NULL, "kind" TEXT NOT NULL, "title" TEXT NOT NULL, "starts_at" INTEGER NOT NULL, "status" TEXT NOT NULL, "linked_medication_id" TEXT NULL, "external_google_id" TEXT NULL, "external_apple_id" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "feeding_log_rows" ("id" TEXT NOT NULL, "schedule_id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "outcome" TEXT NOT NULL, "completed_by" TEXT NOT NULL, "note" TEXT NULL, "at" INTEGER NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "feeding_schedule_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "label" TEXT NOT NULL, "portion_value" REAL NOT NULL, "portion_unit" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "households" ("id" TEXT NOT NULL, "owner_user_id" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "invite_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "code" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "local_document_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "mime_type" TEXT NOT NULL, "path" TEXT NOT NULL, "size_bytes" INTEGER NOT NULL, "kind" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "medications" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "name" TEXT NOT NULL, "dose_text" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "participantes" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "user_id" TEXT NOT NULL, "role" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"), UNIQUE ("user_id"));',
  'CREATE TABLE "pets" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "species" TEXT NOT NULL, "name" TEXT NOT NULL, "physique" TEXT NOT NULL DEFAULT \'\', "age_label" TEXT NOT NULL DEFAULT \'\', "personality" TEXT NOT NULL DEFAULT \'\', "likes" TEXT NOT NULL DEFAULT \'\', "fears" TEXT NOT NULL DEFAULT \'\', "treats_toys_food" TEXT NOT NULL DEFAULT \'\', "care_instructions" TEXT NOT NULL DEFAULT \'\', "medical_notes" TEXT NOT NULL DEFAULT \'\', "photo_path" TEXT NOT NULL DEFAULT \'\', "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "plan_catalog_cache" ("tier" TEXT NOT NULL, "max_seats" INTEGER NOT NULL, "max_local_document_bytes" INTEGER NOT NULL DEFAULT 5242880, "cached_at" INTEGER NOT NULL, PRIMARY KEY ("tier"));',
  'CREATE TABLE "users" ("id" TEXT NOT NULL, "email" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "vaccines" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "name" TEXT NOT NULL, "due_at" INTEGER NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
];

const _schema9 = <String>[
  'CREATE TABLE "calendar_event_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "pet_id" TEXT NULL, "kind" TEXT NOT NULL, "title" TEXT NOT NULL, "starts_at" INTEGER NOT NULL, "status" TEXT NOT NULL, "linked_medication_id" TEXT NULL, "linked_treatment_plan_id" TEXT NULL, "external_google_id" TEXT NULL, "external_apple_id" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "care_task_completion_rows" ("id" TEXT NOT NULL, "task_id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "completed_by" TEXT NOT NULL, "at" INTEGER NOT NULL, "note" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "care_task_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "title" TEXT NOT NULL, "schedule_hint" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "clinical_note_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "author_id" TEXT NOT NULL, "label" TEXT NOT NULL, "title" TEXT NULL, "body" TEXT NOT NULL, "recorded_at" INTEGER NOT NULL, "linked_event_id" TEXT NULL, "linked_lab_result_id" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "expense_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "principal_amount" REAL NOT NULL, "currency" TEXT NOT NULL, "category_code" TEXT NOT NULL, "category_custom" INTEGER NOT NULL DEFAULT 0 CHECK ("category_custom" IN (0, 1)), "recorded_by" TEXT NOT NULL, "occurred_at" INTEGER NOT NULL, "pet_id" TEXT NULL, "note" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "expense_share_rows" ("id" TEXT NOT NULL, "expense_id" TEXT NOT NULL, "participant_id" TEXT NOT NULL, "amount" REAL NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "feeding_log_rows" ("id" TEXT NOT NULL, "schedule_id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "outcome" TEXT NOT NULL, "completed_by" TEXT NOT NULL, "note" TEXT NULL, "at" INTEGER NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "feeding_schedule_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "label" TEXT NOT NULL, "portion_value" REAL NOT NULL, "portion_unit" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "household_currency_rows" ("household_id" TEXT NOT NULL, "currency" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("household_id"));',
  'CREATE TABLE "households" ("id" TEXT NOT NULL, "owner_user_id" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "incident_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "author_id" TEXT NOT NULL, "kind" TEXT NOT NULL, "occurred_at" INTEGER NOT NULL, "note" TEXT NULL, "severity" TEXT NULL, "duration_minutes" INTEGER NULL, "duration_text" TEXT NULL, "photo_document_id" TEXT NULL, "clinical_note_id" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "invite_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "code" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "lab_result_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "title" TEXT NOT NULL, "recorded_at" INTEGER NOT NULL, "clinic" TEXT NULL, "analytes_json" TEXT NOT NULL, "attachment_id" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "local_document_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "mime_type" TEXT NOT NULL, "path" TEXT NOT NULL, "size_bytes" INTEGER NOT NULL, "kind" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "medications" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "name" TEXT NOT NULL, "dose_text" TEXT NOT NULL, "status" TEXT NOT NULL DEFAULT \'active\', "started_at" INTEGER NULL, "ended_at" INTEGER NULL, "note" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "participantes" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "user_id" TEXT NOT NULL, "role" TEXT NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"), UNIQUE ("user_id"));',
  'CREATE TABLE "password_reset_rows" ("token" TEXT NOT NULL, "user_id" TEXT NOT NULL, "expires_at" INTEGER NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("token"));',
  'CREATE TABLE "pets" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "species" TEXT NOT NULL, "name" TEXT NOT NULL, "physique" TEXT NOT NULL DEFAULT \'\', "age_label" TEXT NOT NULL DEFAULT \'\', "personality" TEXT NOT NULL DEFAULT \'\', "likes" TEXT NOT NULL DEFAULT \'\', "fears" TEXT NOT NULL DEFAULT \'\', "treats_toys_food" TEXT NOT NULL DEFAULT \'\', "care_instructions" TEXT NOT NULL DEFAULT \'\', "medical_notes" TEXT NOT NULL DEFAULT \'\', "photo_path" TEXT NOT NULL DEFAULT \'\', "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "preferred_weight_unit" TEXT NOT NULL DEFAULT \'kg\', "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "plan_catalog_cache" ("tier" TEXT NOT NULL, "max_seats" INTEGER NOT NULL, "max_local_document_bytes" INTEGER NOT NULL DEFAULT 5242880, "max_pets" INTEGER NOT NULL DEFAULT 2, "features_json" TEXT NOT NULL DEFAULT \'{}\', "cached_at" INTEGER NOT NULL, PRIMARY KEY ("tier"));',
  'CREATE TABLE "service_appointment_rows" ("id" TEXT NOT NULL, "contact_id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "at" INTEGER NOT NULL, "recorded_by" TEXT NOT NULL, "pet_id" TEXT NULL, "notes" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "service_contact_rows" ("id" TEXT NOT NULL, "household_id" TEXT NOT NULL, "name" TEXT NOT NULL, "role" TEXT NOT NULL, "phone" TEXT NULL, "email" TEXT NULL, "notes" TEXT NULL, "booking_url" TEXT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "treatment_plan_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "name" TEXT NOT NULL, "instructions" TEXT NOT NULL, "starts_at" INTEGER NOT NULL, "ends_at" INTEGER NULL, "status" TEXT NOT NULL, "linked_event_ids_json" TEXT NOT NULL DEFAULT \'[]\', "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "users" ("id" TEXT NOT NULL, "email" TEXT NOT NULL, "password_hash" TEXT NOT NULL DEFAULT \'\', "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "vaccines" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "name" TEXT NOT NULL, "due_at" INTEGER NOT NULL, "status" TEXT NOT NULL DEFAULT \'scheduled\', "applied_at" INTEGER NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
  'CREATE TABLE "weight_entry_rows" ("id" TEXT NOT NULL, "pet_id" TEXT NOT NULL, "value" REAL NOT NULL, "unit" TEXT NOT NULL, "recorded_at" INTEGER NOT NULL, "written_at" INTEGER NOT NULL, PRIMARY KEY ("id"));',
];

void main() {
  test('[REQ-ARCH-001] schema 3 upgrades to 12 without a duplicate attachment_missing column',
      () async {
    await _upgradeHistorical(_schema3, 3);
  });

  test('[REQ-SAL-005] schema 9 from main upgrades to 12 and keeps lab rows readable',
      () async {
    await _upgradeHistorical(_schema9, 9);
  });
}

Future<void> _upgradeHistorical(List<String> schema, int version) async {
  final dir = await Directory.systemTemp.createTemp('muru-schema-');
  addTearDown(() => dir.delete(recursive: true));
  final path = '${dir.path}/muru.db';
  final raw = sqlite3.open(path);
  const max = 64;
  var n = 0;
  for (final sql in schema) {
    if (n >= max) break;
    n++;
    raw.execute(sql);
  }
  raw.userVersion = version;
  raw.dispose();
  final db = MuruDatabase(NativeDatabase(File(path)));
  addTearDown(db.close);
  await db.customSelect('SELECT 1').get();
  final ver = await db.customSelect('PRAGMA user_version').getSingle();
  expect(ver.read<int>('user_version'), 12);
  final cols = await db.customSelect('PRAGMA table_info(lab_result_rows)').get();
  final names = [for (final row in cols) row.read<String>('name')];
  expect(names, contains('attachment_missing'));
}
