locals {
  engine_major = split(".", var.engine_version)[0]
  log_exports  = toset(["postgresql", "upgrade"])
}
