# ==============================================================================
# AWS SECURE ENCLAVE - CORE ARCHITECTURE
# Architected by: Ayham Alhalabi (AV01D)
# ==============================================================================

provider "aws" {
  region = var.aws_region
}

# ------------------------------------------------------------------------------
# 1. CORE VPC & NETWORK SEGMENTATION
# ------------------------------------------------------------------------------
resource "aws_vpc" "secure_enclave" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "armorbyte-secure-vpc"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# Public Subnet (For Bastion Hosts / Application Load Balancers)
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.secure_enclave.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 1)
  map_public_ip_on_launch = true
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "armorbyte-public-subnet"
    Type = "DMZ"
  }
}

# Private Subnet (For Database / Internal Microservices - No direct internet access)
resource "aws_subnet" "private_subnet" {
  vpc_id                  = aws_vpc.secure_enclave.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 2)
  map_public_ip_on_launch = false
  availability_zone       = "${var.aws_region}a"

  tags = {
    Name = "armorbyte-private-subnet"
    Type = "Isolated"
  }
}

# ------------------------------------------------------------------------------
# 2. INTERNET GATEWAY & ROUTING
# ------------------------------------------------------------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.secure_enclave.id

  tags = {
    Name = "armorbyte-igw"
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.secure_enclave.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

# ------------------------------------------------------------------------------
# 3. DEVSECOPS HARDENED SECURITY GROUPS
# ------------------------------------------------------------------------------
resource "aws_security_group" "app_enclave_sg" {
  name        = "armorbyte-strict-app-sg"
  description = "Strict inbound/outbound rules for the secure application enclave"
  vpc_id      = aws_vpc.secure_enclave.id

  # Inbound: Only allow HTTPS (443) from the internet
  ingress {
    description = "Allow TLS inbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Inbound: Allow SSH ONLY from a specific trusted corporate IP (Replace with actual VPN IP)
  ingress {
    description = "Allow SSH from Corporate VPN ONLY"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.corporate_vpn_ip]
  }

  # Outbound: Restrict egress traffic (E.g., prevent reverse shells)
  egress {
    description = "Allow strictly required outbound traffic"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "armorbyte-hardened-sg"
  }
}