CREATE TABLE IF NOT EXISTS "tenant" (
	"id" UUID UNIQUE NOT NULL,
	"name" VARCHAR(255) NOT NULL,
	"create_at" TIMESTAMP NOT NULL,
	PRIMARY KEY("id")
);

CREATE TABLE IF NOT EXISTS "users" (
	"id_user" UUID NOT NULL,
	"id_tenant" UUID NOT NULL,
	"cpf" TEXT NOT NULL,
	"name" VARCHAR(255) NOT NULL,
	"email" VARCHAR(255) NOT NULL,
	"phone" TEXT,
	"birth" DATE NOT NULL,
	"address" VARCHAR(255),
	"created_at" TIMESTAMPTZ NOT NULL,
	"password_hash" TEXT NOT NULL,
	PRIMARY KEY("id_user"),
    UNIQUE ("id_tenant", "cpf")
);

CREATE TABLE IF NOT EXISTS "account_pay" (
	"id_account_pay" UUID NOT NULL,
	"id_user" UUID NOT NULL,
	"created_at" TIMESTAMPTZ NOT NULL,
	"balance" DECIMAL(15, 2) NOT NULL,
	PRIMARY KEY("id_account_pay")
);

CREATE TABLE IF NOT EXISTS "pix_key" (
	"id_pix" UUID NOT NULL,
	"id_account" UUID NOT NULL,
	"key_value" VARCHAR(255) UNIQUE NOT NULL,
	"key_type" VARCHAR(20) NOT NULL,
	"create_at" TIMESTAMPTZ NOT NULL,
	PRIMARY KEY("id_pix")
);

CREATE TABLE IF NOT EXISTS "transfer" (
	"id_transfer" UUID NOT NULL,
	"id_account_origin" UUID NOT NULL CHECK("id_account_origin" <> "id_account_destine"),
	"id_account_destine" UUID NOT NULL CHECK("id_account_origin" <> "id_account_destine"),
	"idempotency_key" UUID UNIQUE NOT NULL,
	"create_at" TIMESTAMPTZ NOT NULL,
	"amount" DECIMAL(15, 2) NOT NULL CHECK("amount" > 0),
	"status" VARCHAR(20) NOT NULL CHECK("status" IN ('pending', 'completed', 'failed')),
	PRIMARY KEY("id_transfer")
);

CREATE TABLE IF NOT EXISTS "entry" (
	"id_entry" UUID NOT NULL,
	"id_account" UUID NOT NULL,
	"id_transfer" UUID NOT NULL,
	"balance_entry" DECIMAL(15, 2) NOT NULL,
	"create_at" TIMESTAMPTZ NOT NULL,
	"type" VARCHAR(20) NOT NULL CHECK("type" IN ('credit', 'debit')),
	PRIMARY KEY("id_entry")
);


ALTER TABLE "users"
ADD FOREIGN KEY("id_tenant") REFERENCES "tenant"("id")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "account_pay" ADD UNIQUE ("id_user");
ALTER TABLE "account_pay"
ADD FOREIGN KEY ("id_user") REFERENCES "users" ("id_user")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "transfer"
ADD FOREIGN KEY("id_account_origin") REFERENCES "account_pay"("id_account_pay")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "entry"
ADD FOREIGN KEY("id_account") REFERENCES "account_pay"("id_account_pay")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "pix_key"
ADD FOREIGN KEY("id_account") REFERENCES "account_pay"("id_account_pay")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "transfer"
ADD FOREIGN KEY("id_account_destine") REFERENCES "account_pay"("id_account_pay")
ON UPDATE NO ACTION ON DELETE NO ACTION;
ALTER TABLE "entry"
ADD FOREIGN KEY("id_transfer") REFERENCES "transfer"("id_transfer")
ON UPDATE NO ACTION ON DELETE NO ACTION;