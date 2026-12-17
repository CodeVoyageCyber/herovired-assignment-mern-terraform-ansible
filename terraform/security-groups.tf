# ==========================================
# Web Server Security Group
# ==========================================

resource "aws_security_group" "web" {
  name        = "travel-memory-web-sg"
  description = "Security group for TravelMemory web server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "travel-memory-web-sg"
  }
}

# SSH - only from my IP
resource "aws_vpc_security_group_ingress_rule" "web_ssh" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4 = "${var.admin_ip}/32"
  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  description = "SSH from my IP"
}

# HTTP
resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"

  description = "HTTP access"
}

# Application port
resource "aws_vpc_security_group_ingress_rule" "web_app" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 3000
  to_port     = 3000
  ip_protocol = "tcp"

  description = "TravelMemory application"
}

# Allow all outbound traffic
resource "aws_vpc_security_group_egress_rule" "web_all_outbound" {
  security_group_id = aws_security_group.web.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow outbound traffic"
}


# ==========================================
# Database Security Group
# ==========================================

resource "aws_security_group" "database" {
  name        = "travel-memory-db-sg"
  description = "Security group for MongoDB server"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "travel-memory-db-sg"
  }
}

# MongoDB - ONLY from Web Server
resource "aws_vpc_security_group_ingress_rule" "database_mongodb" {
  security_group_id = aws_security_group.database.id

  referenced_security_group_id = aws_security_group.web.id

  from_port   = 27017
  to_port     = 27017
  ip_protocol = "tcp"

  description = "MongoDB access from web server"
}

# SSH - initially from Web Server
resource "aws_vpc_security_group_ingress_rule" "database_ssh" {
  security_group_id = aws_security_group.database.id

  referenced_security_group_id = aws_security_group.web.id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"

  description = "SSH from web server"
}

# Allow all outbound traffic
resource "aws_vpc_security_group_egress_rule" "database_all_outbound" {
  security_group_id = aws_security_group.database.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"

  description = "Allow outbound traffic"
}