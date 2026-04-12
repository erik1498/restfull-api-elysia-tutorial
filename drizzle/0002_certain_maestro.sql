ALTER TABLE `barang_tab` ADD `created_at` timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL;--> statement-breakpoint
ALTER TABLE `barang_tab` ADD `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP NOT NULL ON UPDATE CURRENT_TIMESTAMP;--> statement-breakpoint
ALTER TABLE `barang_tab` ADD `created_by` varchar(36) NOT NULL;--> statement-breakpoint
ALTER TABLE `barang_tab` ADD `updated_by` varchar(36) DEFAULT 'Empty';--> statement-breakpoint
ALTER TABLE `barang_tab` ADD `enabled` boolean DEFAULT true;