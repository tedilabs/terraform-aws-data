mock_provider "aws" {
  alias = "mock"
  mock_data "aws_subnet" {
    defaults = {
      vpc_id            = "vpc-0123456789abcdef0"
      availability_zone = "us-east-1a"
    }
  }
}

run "all_protocols_without_ports" {
  command = plan

  providers = { aws = aws.mock }

  module {
    source = "./tests/fixtures/security-group"
  }

  variables {
    vpc_association = { enabled = true, subnet = "subnet-0123456789abcdef0", default_security_group = { ingress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"] }], egress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"] }] } }
  }

  assert {
    condition     = output.vpc_association.vpc == "vpc-0123456789abcdef0" && length(output.vpc_association.security_groups) == 1
    error_message = "The Glue connection must create and attach the requested security group."
  }
}

run "legacy_all_protocol_ports" {
  command = plan

  providers = { aws = aws.mock }

  module {
    source = "./tests/fixtures/security-group"
  }

  variables {
    vpc_association = { enabled = true, subnet = "subnet-0123456789abcdef0", default_security_group = { ingress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"], from_port = 1, to_port = 65535 }], egress_rules = [{ id = "test", protocol = "-1", ipv4_cidrs = ["10.0.0.0/8"], from_port = 1, to_port = 65535 }] } }
  }

  assert {
    condition     = output.vpc_association.vpc == "vpc-0123456789abcdef0" && length(output.vpc_association.security_groups) == 1
    error_message = "The Glue connection must create and attach the requested security group."
  }
}

run "tcp_udp_ports" {
  command = plan

  providers = { aws = aws.mock }

  module {
    source = "./tests/fixtures/security-group"
  }

  variables {
    vpc_association = { enabled = true, subnet = "subnet-0123456789abcdef0", default_security_group = { ingress_rules = [{ id = "test", protocol = "tcp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 443, to_port = 443 }], egress_rules = [{ id = "test", protocol = "udp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 53, to_port = 53 }] } }
  }

  assert {
    condition     = output.vpc_association.vpc == "vpc-0123456789abcdef0" && length(output.vpc_association.security_groups) == 1
    error_message = "The Glue connection must create and attach the requested security group."
  }
}

run "icmp_type_and_code" {
  command = plan

  providers = { aws = aws.mock }

  module {
    source = "./tests/fixtures/security-group"
  }

  variables {
    vpc_association = { enabled = true, subnet = "subnet-0123456789abcdef0", default_security_group = { ingress_rules = [{ id = "test", protocol = "icmp", ipv4_cidrs = ["10.0.0.0/8"], from_port = 8, to_port = -1 }], egress_rules = [{ id = "test", protocol = "icmpv6", ipv4_cidrs = ["10.0.0.0/8"], from_port = 128, to_port = 0 }] } }
  }

  assert {
    condition     = output.vpc_association.vpc == "vpc-0123456789abcdef0" && length(output.vpc_association.security_groups) == 1
    error_message = "The Glue connection must create and attach the requested security group."
  }
}
