module "vpc" {
    source = "terraform-aws-module/vpc/aws"
    version = "5.1.0"

    name = "finance-me-vpc"
    cidr = "10.0.0.0/16"

    azs = ["us-east-1a", "us-east-1b"]
    public_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
    private_subnets = ["10.0.3.0/24", "10.0.4.0/24"]


    enable_nat_gateway = true
    single_nat_gateway = true

    tags = {
        Terraform   = "true"
        Environment = "dev"
    }
}


resource "aws_instance" "jenkins" {
    ami           = "ami-021a584b49225376d"
    instance_type = "t2.medium"
    subnet_id     = module.vpc.public_subnets[0]
    key_name      = var.key_pair
    vpc_security_group_ids = [aws_security_group.jenkins_sg.id]
    iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
    tags = {
        Name = "Jenkins-Server"
    }
}


resource "aws_security_group" "jenkins_sg" {
  name   = "jenkins-sg"
  vpc_id = module.vpc.vpc_id

  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "ec2_role" {
  name = "finance-me-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}


resource "aws_iam_role_policy_attachment" "attach_s3" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}


resource "aws_iam_instance_profile" "ec2_profile" {
  name = "finance-me-instance-profile"
  role = aws_iam_role.ec2_role.name
}

