data "aws_ami" "ubuntu" {
  most_recent = true

  owners = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_key_pair" "travel_memory" {
  key_name   = var.key_name
  public_key = file("${pathexpand("~")}/.ssh/travel-memory-key.pub")

  tags = {
    Name = "travel-memory-key"
  }
}

resource "aws_instance" "web" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.web.id
  ]

  key_name = aws_key_pair.travel_memory.key_name

  associate_public_ip_address = true

  tags = {
    Name = "travel-memory-web"
    Role = "web"
  }
}

resource "aws_instance" "database" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id = aws_subnet.private.id

  vpc_security_group_ids = [
    aws_security_group.database.id
  ]

  key_name = aws_key_pair.travel_memory.key_name

  associate_public_ip_address = false

  tags = {
    Name = "travel-memory-database"
    Role = "database"
  }
}