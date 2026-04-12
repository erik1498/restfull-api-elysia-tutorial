CREATE TABLE `audit_log_tab` (
	`id` int AUTO_INCREMENT NOT NULL,
	`uuid` varchar(36),
	`user_uuid` varchar(36),
	`action` varchar(50) NOT NULL,
	`entity` varchar(50) NOT NULL,
	`entity_uuid` varchar(36),
	`old_data` json,
	`new_data` json,
	`request_id` varchar(36) NOT NULL,
	`ip_address` varchar(45),
	`user_agent` varchar(512),
	`created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT `audit_log_tab_id` PRIMARY KEY(`id`)
);
