-- Schema für webhook-listener
-- Idempotent: kann mehrfach ausgeführt werden (IF NOT EXISTS).
-- Spiegelt den Stand der Produktivdatenbank "webhooks" (MariaDB, utf8mb4).

CREATE DATABASE IF NOT EXISTS `webhooks`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `webhooks`;

CREATE TABLE IF NOT EXISTS `call_events` (
  `id`                    INT(11)      NOT NULL AUTO_INCREMENT,
  `received_at`           DATETIME     DEFAULT NULL,
  `session_id`            VARCHAR(50)  DEFAULT NULL,
  `extension_id`          VARCHAR(50)  DEFAULT NULL,
  `owner_id`              VARCHAR(50)  DEFAULT NULL,
  `telephony_session_id`  VARCHAR(100) DEFAULT NULL,
  `direction`             VARCHAR(20)  DEFAULT NULL,
  `from_number`           VARCHAR(50)  DEFAULT NULL,
  `from_name`             VARCHAR(100) DEFAULT NULL,
  `to_number`             VARCHAR(50)  DEFAULT NULL,
  `to_name`               VARCHAR(100) DEFAULT NULL,
  `queue_name`            VARCHAR(100) DEFAULT NULL,
  `origin_type`           VARCHAR(50)  DEFAULT NULL,
  `sequence`              INT(11)      DEFAULT NULL,
  `status_code`           VARCHAR(50)  DEFAULT NULL,
  `disconnect_reason`     VARCHAR(50)  DEFAULT NULL,
  `missed_call`           TINYINT(1)   DEFAULT NULL,
  `payload`               LONGTEXT     CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL
                          CHECK (JSON_VALID(`payload`)),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `presence_events` (
  `id`                          INT(11)     NOT NULL AUTO_INCREMENT,
  `received_at`                 DATETIME    DEFAULT NULL,
  `extension_id`                VARCHAR(50) DEFAULT NULL,
  `owner_id`                    VARCHAR(50) DEFAULT NULL,
  `presence_status`             VARCHAR(50) DEFAULT NULL,
  `user_status`                 VARCHAR(50) DEFAULT NULL,
  `dnd_status`                  VARCHAR(50) DEFAULT NULL,
  `dnd_status_personal`         VARCHAR(50) DEFAULT NULL,
  `telephony_status`            VARCHAR(50) DEFAULT NULL,
  `aggregated_telephony_status` VARCHAR(50) DEFAULT NULL,
  `meeting_status`              VARCHAR(50) DEFAULT NULL,
  `accept_call_queue_calls`     TINYINT(1)  DEFAULT NULL,
  `allow_see_my_presence`       TINYINT(1)  DEFAULT NULL,
  `payload`                     LONGTEXT    CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL
                                CHECK (JSON_VALID(`payload`)),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
