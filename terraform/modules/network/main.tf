resource "alicloud_vpc" "this" {
  vpc_name   = "${var.name_prefix}-vpc"
  cidr_block = var.vpc_cidr
  tags       = var.tags
}

resource "alicloud_vswitch" "public" {
  count        = length(var.availability_zones)
  vpc_id       = alicloud_vpc.this.id
  cidr_block   = var.public_cidrs[count.index]
  zone_id      = var.availability_zones[count.index]
  vswitch_name = "${var.name_prefix}-public-${count.index + 1}"
  tags         = var.tags
}

resource "alicloud_vswitch" "app" {
  count        = length(var.availability_zones)
  vpc_id       = alicloud_vpc.this.id
  cidr_block   = var.app_cidrs[count.index]
  zone_id      = var.availability_zones[count.index]
  vswitch_name = "${var.name_prefix}-app-${count.index + 1}"
  tags         = var.tags
}

resource "alicloud_vswitch" "data" {
  count        = length(var.availability_zones)
  vpc_id       = alicloud_vpc.this.id
  cidr_block   = var.data_cidrs[count.index]
  zone_id      = var.availability_zones[count.index]
  vswitch_name = "${var.name_prefix}-data-${count.index + 1}"
  tags         = var.tags
}

resource "alicloud_nat_gateway" "this" {
  vpc_id               = alicloud_vpc.this.id
  nat_gateway_name     = "${var.name_prefix}-nat"
  payment_type         = "PayAsYouGo"
  vswitch_id           = alicloud_vswitch.public[0].id
  nat_type             = "Enhanced"
  internet_charge_type = "PayByLcu"
  tags                 = var.tags
}

resource "alicloud_eip_address" "nat" {
  address_name         = "${var.name_prefix}-nat-eip"
  bandwidth            = 100
  internet_charge_type = "PayByTraffic"
  payment_type         = "PayAsYouGo"
  tags                 = var.tags
}

resource "alicloud_eip_association" "nat" {
  allocation_id = alicloud_eip_address.nat.id
  instance_id   = alicloud_nat_gateway.this.id
  instance_type = "Nat"
}

resource "alicloud_snat_entry" "app" {
  count             = length(alicloud_vswitch.app)
  snat_table_id     = alicloud_nat_gateway.this.snat_table_ids
  source_vswitch_id = alicloud_vswitch.app[count.index].id
  snat_ip           = alicloud_eip_address.nat.ip_address
  depends_on        = [alicloud_eip_association.nat]
}

# Route tables for private subnets should route default traffic through NAT.
# Verify route table resource/association behavior for your provider version.
resource "alicloud_route_table" "private" {
  vpc_id           = alicloud_vpc.this.id
  route_table_name = "${var.name_prefix}-private-rt"
  associate_type   = "VSwitch"
  tags             = var.tags
}

resource "alicloud_route_entry" "private_nat" {
  route_table_id        = alicloud_route_table.private.id
  destination_cidrblock = "0.0.0.0/0"
  nexthop_type          = "NatGateway"
  nexthop_id            = alicloud_nat_gateway.this.id
}

resource "alicloud_route_table_attachment" "app" {
  count          = length(alicloud_vswitch.app)
  vswitch_id     = alicloud_vswitch.app[count.index].id
  route_table_id = alicloud_route_table.private.id
}

resource "alicloud_route_table_attachment" "data" {
  count          = length(alicloud_vswitch.data)
  vswitch_id     = alicloud_vswitch.data[count.index].id
  route_table_id = alicloud_route_table.private.id
}
