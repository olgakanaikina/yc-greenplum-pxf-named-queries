# Infrastructure for Yandex Managed Service for Greenplum® and Yandex Managed Service for PostgreSQL clusters
#
# RU: https://cloud.yandex.ru/docs/tutorials/dataplatform/pxf-named-queries
# EN: https://cloud.yandex.en/docs/tutorials/dataplatform/pxf-named-queries

locals {
  # The following settings are to be specified by the user. Change them as you wish.

  # Settings for the Managed Service for Greenplum® cluster:
  mgp_version  = "" # Greenplum® version
  mgp_password = "" # Greenplum® admin's password

  # Settings for the Managed Service for PostgreSQL cluster:
  mpg_version  = "" # PostgreSQL version. For available versions, see https://cloud.yandex/en/docs/managed-postgresql/operations/cluster-version-update.
  mpg_password = "" # PostgreSQL admin's password

  # The following settings are predefined. Change them only if necessary.

  # Settings for the Managed Service for Greenplum® cluster:
  mgp_network_name        = "mgp-network"        # Name of the network for the Managed Service for Greenplum® cluster
  mgp_subnet_name         = "mgp-subnet-a"       # Name of the subnet for the Managed Service for Greenplum® cluster
  mgp_security_group_name = "mgp-security-group" # Name of the security group for the Managed Service for Greenplum® cluster
  mgp_gateway             = "mgp-gateway"        # Name of the NAT gateway for the Managed Service for Greenplum® cluster
  mgp_route_table         = "mgp-rt"             # Name of the route table for the Managed Service for Greenplum® cluster
  mgp_cluster_name        = "mgp-cluster"        # Name of the Managed Service for Greenplum® cluster
  mgp_username            = "mgp-user"           # Username of the Managed Service for Greenplum® cluster

  # Settings for the Managed Service for PostgreSQL cluster:
  mpg_network_name        = "mpg-network"        # Name of the network for the Managed Service for PostgreSQL cluster
  mpg_subnet_name         = "mpg-subnet-a"       # Name of the subnet for the Managed Service for PostgreSQL cluster
  mpg_security_group_name = "mpg-security-group" # Name of the security group for the Managed Service for PostgreSQL cluster
  mpg_gateway             = "mpg-gateway"        # Name of the NAT gateway for the Managed Service for PostgreSQL cluster
  mpg_route_table         = "mpg-rt"             # Name of the route table for the Managed Service for PostgreSQL cluster
  mpg_cluster_name        = "mpg-cluster"        # Name of the Managed Service for PostgreSQL cluster
  mpg_db_name             = "mpg-db"             # Name of the Managed Service for PostgreSQL cluster database
  mpg_username            = "mpg-user"           # Username of the Managed Service for PostgreSQL cluster

}

resource "yandex_vpc_network" "mgp-network" {
  description = "Network for the Managed Service for Greenplum® cluster"
  name        = local.mgp_network_name
}

resource "yandex_vpc_network" "mpg-network" {
  description = "Network for the Managed Service for PostgreSQL cluster"
  name        = local.mpg_network_name
}

resource "yandex_vpc_subnet" "mgp-subnet-a" {
  description    = "Subnet in the ru-central1-a availability zone for the Managed Service for Greenplum® cluster"
  name           = local.mgp_subnet_name
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.mgp-network.id
  v4_cidr_blocks = ["10.128.0.0/18"]
  route_table_id = yandex_vpc_route_table.mgp-rt.id
}

resource "yandex_vpc_subnet" "mpg-subnet-a" {
  description    = "Subnet in the ru-central1-a availability zone for the Managed Service for PostgreSQL cluster"
  name           = local.mpg_subnet_name
  zone           = "ru-central1-a"
  network_id     = yandex_vpc_network.mpg-network.id
  v4_cidr_blocks = ["10.129.0.0/24"]
  route_table_id = yandex_vpc_route_table.mpg-rt.id
}

resource "yandex_vpc_security_group" "mgp-security-group" {
  description = "Security group for the Managed Service for Greenplum® cluster"
  network_id  = yandex_vpc_network.mgp-network.id
  name        = local.mgp_security_group_name


  ingress {
    description    = "Allow all incoming traffic"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "Allow all outgoing traffic"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "mpg-security-group" {
  description = "Security group for the Managed Service for PostgreSQL cluster"
  network_id  = yandex_vpc_network.mpg-network.id
  name        = local.mpg_security_group_name

  ingress {
    description    = "Allow all incoming traffic"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description    = "Allow all outgoing traffiс"
    protocol       = "ANY"
    from_port      = 0
    to_port        = 65535
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_gateway" "mgp-gateway" {
  description = "NAT gateway for the Managed Service for Greenplum® cluster"
  name        = local.mgp_gateway
}

resource "yandex_vpc_route_table" "mgp-rt" {
  description = "Route table for the Managed Service for Greenplum® cluster"
  name        = local.mgp_route_table
  network_id  = yandex_vpc_network.mgp-network.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.mgp-gateway.id
  }
}

resource "yandex_vpc_gateway" "mpg-gateway" {
  description = "NAT gateway for the Managed Service for PostgreSQL cluster"
  name        = local.mpg_gateway
}

resource "yandex_vpc_route_table" "mpg-rt" {
  description = "Route table for the Managed Service for PostgreSQL cluster"
  name        = local.mpg_route_table
  network_id  = yandex_vpc_network.mpg-network.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.mpg-gateway.id
  }
}

resource "yandex_mdb_greenplum_cluster" "mgp-cluster" {
  description        = "Managed Service for Greenplum® cluster"
  name               = local.mgp_cluster_name
  environment        = "PRODUCTION"
  network_id         = yandex_vpc_network.mgp-network.id
  zone               = "ru-central1-a"
  subnet_id          = yandex_vpc_subnet.mgp-subnet-a.id
  assign_public_ip   = true
  version            = local.mgp_version
  master_host_count  = 2
  segment_host_count = 2
  segment_in_host    = 1
  master_subcluster {
    resources {
      resource_preset_id = "s3-c8-m32" # 8 vCPU, 32 GB RAM
      disk_size          = 10          # GB
      disk_type_id       = "network-ssd"
    }
  }
  segment_subcluster {
    resources {
      resource_preset_id = "s3-c8-m32" # 8 vCPU, 32 GB RAM
      disk_size          = 93          # GB
      disk_type_id       = "network-ssd-nonreplicated"
    }
  }

  user_name     = local.mgp_username
  user_password = local.mgp_password

  security_group_ids = [yandex_vpc_security_group.mgp-security-group.id]
}

resource "yandex_mdb_postgresql_cluster" "mpg-cluster" {
  description        = "Managed Service for PostgreSQL cluster"
  name               = "mpg-cluster"
  environment        = "PRODUCTION"
  network_id         = yandex_vpc_network.mpg-network.id
  security_group_ids = [yandex_vpc_security_group.mpg-security-group.id]

  config {
    version = local.mpg_version
    resources {
      resource_preset_id = "s2.micro"
      disk_type_id       = "network-ssd"
      disk_size          = "10"
    }
  }

  host {
    zone             = "ru-central1-a"
    subnet_id        = yandex_vpc_subnet.mpg-subnet-a.id
    assign_public_ip = true
  }
}

resource "yandex_mdb_postgresql_database" "mpg-db" {
  cluster_id = yandex_mdb_postgresql_cluster.mpg-cluster.id
  name       = local.mpg_db_name
  owner      = yandex_mdb_postgresql_user.mpg-user.name
}

resource "yandex_mdb_postgresql_user" "mpg-user" {
  cluster_id = yandex_mdb_postgresql_cluster.mpg-cluster.id
  name       = local.mpg_username
  password   = local.mpg_password
}
