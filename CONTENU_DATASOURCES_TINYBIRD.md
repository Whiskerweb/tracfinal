# 📋 CONTENU COMPLET DES DATASOURCES TINYBIRD

**Date** : 5 décembre 2025  
**Guide** : Copier-coller le contenu de chaque section dans Tinybird UI

---

## 🎯 INSTRUCTIONS

1. Aller sur **https://cloud.tinybird.co/gcp/europe-west2/traaaction**
2. Cliquer sur **"Data sources"** → **"New Data Source"**
3. Pour chaque datasource ci-dessous :
   - Copier le contenu complet
   - Coller dans l'éditeur Tinybird
   - Cliquer **"Create"**

---

## 1. traaaction_click_events

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `alias_link_id` Nullable(String) `json:$.alias_link_id`,
    `url` String `json:$.url`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `user_id` Nullable(Int64) `json:$.user_id`,
    `identity_hash` Nullable(String) `json:$.identity_hash`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `continent` LowCardinality(String) `json:$.continent`,
    `vercel_region` Nullable(String) `json:$.vercel_region`,
    `trigger` String `json:$.trigger`,
    `workspace_id` Nullable(String) `json:$.workspace_id`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id, click_id"
```

---

## 2. traaaction_lead_events

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `event_id` String `json:$.event_id`,
    `event_name` String `json:$.event_name`,
    `customer_id` String `json:$.customer_id`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `url` String `json:$.url`,
    `continent` LowCardinality(String) `json:$.continent`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `metadata` String `json:$.metadata`,
    `trigger` String `json:$.trigger`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`,
    `workspace_id` Nullable(String) `json:$.workspace_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id, customer_id"
```

---

## 3. traaaction_sale_events

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `event_id` String `json:$.event_id`,
    `event_name` String `json:$.event_name`,
    `customer_id` String `json:$.customer_id`,
    `payment_processor` LowCardinality(String) `json:$.payment_processor`,
    `invoice_id` String `json:$.invoice_id`,
    `amount` UInt32 `json:$.amount`,
    `currency` LowCardinality(String) `json:$.currency`,
    `click_id` String `json:$.click_id`,
    `link_id` String `json:$.link_id`,
    `url` String `json:$.url`,
    `continent` LowCardinality(String) `json:$.continent`,
    `country` LowCardinality(String) `json:$.country`,
    `city` String `json:$.city`,
    `region` String `json:$.region`,
    `latitude` String `json:$.latitude`,
    `longitude` String `json:$.longitude`,
    `device` LowCardinality(String) `json:$.device`,
    `device_model` LowCardinality(String) `json:$.device_model`,
    `device_vendor` LowCardinality(String) `json:$.device_vendor`,
    `browser` LowCardinality(String) `json:$.browser`,
    `browser_version` String `json:$.browser_version`,
    `os` LowCardinality(String) `json:$.os`,
    `os_version` String `json:$.os_version`,
    `engine` LowCardinality(String) `json:$.engine`,
    `engine_version` String `json:$.engine_version`,
    `cpu_architecture` LowCardinality(String) `json:$.cpu_architecture`,
    `ua` String `json:$.ua`,
    `bot` UInt8 `json:$.bot`,
    `referer` String `json:$.referer`,
    `referer_url` String `json:$.referer_url`,
    `ip` String `json:$.ip`,
    `qr` UInt8 `json:$.qr`,
    `metadata` String `json:$.metadata`,
    `trigger` String `json:$.trigger`,
    `domain` Nullable(String) `json:$.domain`,
    `key` Nullable(String) `json:$.key`,
    `workspace_id` Nullable(String) `json:$.workspace_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id"
```

---

## 4. traaaction_click_events_mv

```
# Data Source created from Pipe 'traaaction_click_events_pipe'

SCHEMA >
    `timestamp` DateTime64(3),
    `click_id` String,
    `workspace_id` LowCardinality(String),
    `link_id` String,
    `domain` String,
    `key` String,
    `url` String,
    `continent` LowCardinality(String),
    `country` LowCardinality(String),
    `city` LowCardinality(String),
    `region` LowCardinality(String),
    `latitude` String,
    `longitude` String,
    `device` LowCardinality(String),
    `browser` LowCardinality(String),
    `os` LowCardinality(String),
    `trigger` String,
    `ua` String,
    `referer` String,
    `referer_url` String,
    `ip` String,
    `identity_hash` String,
    `device_model` LowCardinality(String),
    `device_vendor` LowCardinality(String),
    `browser_version` String,
    `os_version` String,
    `engine` LowCardinality(String),
    `engine_version` String,
    `cpu_architecture` LowCardinality(String),
    `qr` UInt8,
    `bot` UInt8

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "workspace_id, link_id, timestamp"
```

---

## 5. traaaction_lead_events_mv

```
# Data Source created from Pipe 'traaaction_lead_events_pipe'

SCHEMA >
    `timestamp` DateTime64(3),
    `click_id` String,
    `workspace_id` LowCardinality(String),
    `link_id` String,
    `domain` String,
    `key` String,
    `url` String,
    `event_id` String,
    `event_name` String,
    `customer_id` String,
    `metadata` String,
    `continent` LowCardinality(String),
    `country` LowCardinality(String),
    `city` LowCardinality(String),
    `region` LowCardinality(String),
    `latitude` String,
    `longitude` String,
    `device` LowCardinality(String),
    `browser` LowCardinality(String),
    `os` LowCardinality(String),
    `trigger` String,
    `ua` String,
    `referer` String,
    `referer_url` String,
    `ip` String,
    `device_model` LowCardinality(String),
    `device_vendor` LowCardinality(String),
    `browser_version` String,
    `os_version` String,
    `engine` LowCardinality(String),
    `engine_version` String,
    `cpu_architecture` LowCardinality(String),
    `qr` UInt8,
    `bot` UInt8

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "workspace_id, link_id, timestamp"
```

---

## 6. traaaction_sale_events_mv

```
# Data Source created from Pipe 'traaaction_sale_events_pipe'

SCHEMA >
    `timestamp` DateTime64(3),
    `click_id` String,
    `workspace_id` LowCardinality(String),
    `link_id` String,
    `domain` String,
    `key` String,
    `url` String,
    `event_id` String,
    `event_name` String,
    `customer_id` String,
    `payment_processor` LowCardinality(String),
    `invoice_id` String,
    `amount` UInt32,
    `sale_type` String,
    `metadata` String,
    `continent` LowCardinality(String),
    `country` LowCardinality(String),
    `city` LowCardinality(String),
    `region` LowCardinality(String),
    `latitude` String,
    `longitude` String,
    `device` LowCardinality(String),
    `browser` LowCardinality(String),
    `os` LowCardinality(String),
    `trigger` String,
    `ua` String,
    `referer` String,
    `referer_url` String,
    `ip` String,
    `device_model` LowCardinality(String),
    `device_vendor` LowCardinality(String),
    `browser_version` String,
    `os_version` String,
    `engine` LowCardinality(String),
    `engine_version` String,
    `cpu_architecture` LowCardinality(String),
    `qr` UInt8,
    `bot` UInt8

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "workspace_id, link_id, timestamp"
```

---

## 7. traaaction_click_events_id

```
# Data Source created from Pipe 'traaaction_click_events_id_pipe'

SCHEMA >
    `timestamp` DateTime64(3),
    `click_id` String,
    `workspace_id` LowCardinality(String),
    `link_id` String,
    `domain` String,
    `key` String,
    `url` String,
    `continent` LowCardinality(String),
    `country` LowCardinality(String),
    `city` LowCardinality(String),
    `region` LowCardinality(String),
    `latitude` String,
    `longitude` String,
    `device` LowCardinality(String),
    `browser` LowCardinality(String),
    `os` LowCardinality(String),
    `trigger` String,
    `ua` String,
    `referer` String,
    `referer_url` String,
    `ip` String,
    `identity_hash` String,
    `device_model` LowCardinality(String),
    `device_vendor` LowCardinality(String),
    `browser_version` String,
    `os_version` String,
    `engine` LowCardinality(String),
    `engine_version` String,
    `cpu_architecture` LowCardinality(String),
    `qr` UInt8,
    `bot` UInt8

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "tuple()"
ENGINE_SORTING_KEY "click_id"
ENGINE_SETTINGS "index_granularity = 256"
```

---

## 8. traaaction_links_metadata

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime `json:$.timestamp` DEFAULT now(),
    `link_id` String `json:$.link_id`,
    `domain` String `json:$.domain`,
    `key` String `json:$.key`,
    `url` String `json:$.url`,
    `tag_ids` Array(String) `json:$.tag_ids[:]`,
    `workspace_id` String `json:$.workspace_id`,
    `created_at` DateTime64(3) `json:$.created_at`,
    `deleted` UInt8 `json:$.deleted`,
    `program_id` String `json:$.program_id`,
    `tenant_id` String `json:$.tenant_id`,
    `partner_id` String `json:$.partner_id`,
    `folder_id` String `json:$.folder_id`,
    `partner_group_id` String `json:$.partner_group_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYear(timestamp)"
ENGINE_SORTING_KEY "timestamp, link_id, workspace_id"
```

---

## 9. traaaction_links_metadata_latest

```
# Data Source created from Pipe 'traaaction_links_metadata_pipe'

SCHEMA >
    `timestamp` DateTime,
    `workspace_id` LowCardinality(String),
    `link_id` String,
    `domain` String,
    `key` String,
    `url` String,
    `program_id` LowCardinality(String),
    `partner_id` String,
    `partner_group_id` String,
    `folder_id` String,
    `tag_ids` Array(String),
    `tenant_id` String,
    `created_at` DateTime64(3),
    `deleted` UInt8

ENGINE "ReplacingMergeTree"
ENGINE_SORTING_KEY "workspace_id, link_id"
ENGINE_VER "timestamp"
ENGINE_IS_DELETED "deleted"
```

---

## 10. traaaction_conversion_events_log

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `workspace_id` String `json:$.workspace_id`,
    `link_id` String `json:$.link_id`,
    `path` String `json:$.path`,
    `body` String `json:$.body`,
    `error` String `json:$.error`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, workspace_id"
ENGINE_TTL "toDateTime(timestamp) + toIntervalDay(90)"
```

---

## 11. traaaction_import_error_logs

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `workspace_id` String `json:$.workspace_id`,
    `import_id` String `json:$.import_id`,
    `source` String `json:$.source`,
    `entity` String `json:$.entity`,
    `entity_id` String `json:$.entity_id`,
    `code` String `json:$.code`,
    `message` String `json:$.message`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, workspace_id, import_id"
ENGINE_TTL "toDateTime(timestamp) + toIntervalDay(180)"
```

---

## 12. traaaction_first_sale_mv

```
# Data Source created from Pipe 'traaaction_first_sale_pipe'

SCHEMA >
    `customer_id` String,
    `link_id` String,
    `first_sale_state` AggregateFunction(min, DateTime64(3))

ENGINE "AggregatingMergeTree"
ENGINE_SORTING_KEY "customer_id, link_id"
```

---

## 13. traaaction_webhook_events

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `timestamp` DateTime64(3) `json:$.timestamp` DEFAULT now(),
    `event_id` String `json:$.event_id`,
    `webhook_id` String `json:$.webhook_id`,
    `url` String `json:$.url`,
    `event` LowCardinality(String) `json:$.event`,
    `http_status` UInt16 `json:$.http_status`,
    `request_body` String `json:$.request_body`,
    `response_body` String `json:$.response_body`,
    `message_id` String `json:$.message_id`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "timestamp, webhook_id, event_id"
```

---

## 14. traaaction_audit_logs

```
TOKEN "traaaction_tinybird_token" APPEND


SCHEMA >
    `id` String `json:$.id`,
    `timestamp` DateTime64(3) `json:$.timestamp`,
    `workspace_id` String `json:$.workspace_id`,
    `program_id` String `json:$.program_id`,
    `action` LowCardinality(String) `json:$.action`,
    `actor_id` String `json:$.actor_id`,
    `actor_type` LowCardinality(String) `json:$.actor_type`,
    `actor_name` String `json:$.actor_name`,
    `targets` String `json:$.targets`,
    `description` String `json:$.description`,
    `ip_address` String `json:$.ip_address`,
    `user_agent` String `json:$.user_agent`,
    `metadata` String `json:$.metadata`

ENGINE "MergeTree"
ENGINE_PARTITION_KEY "toYYYYMM(timestamp)"
ENGINE_SORTING_KEY "workspace_id, program_id, timestamp"
ENGINE_TTL "toDateTime(timestamp) + toIntervalYear(1)"
```

---

## ✅ VÉRIFICATION

Après avoir créé toutes les datasources :

1. Aller dans **"Data sources"** dans Tinybird UI
2. Vérifier que vous avez les **14 datasources** `traaaction_*`
3. Comparer les schémas avec les `dub_*` correspondantes

---

**Status** : ⚠️ **PRÊT POUR DÉPLOIEMENT MANUEL**  
**URL** : https://cloud.tinybird.co/gcp/europe-west2/traaaction


