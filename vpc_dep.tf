terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "~> 5.41.0"
        }
    }
}

provider "aws" {
    region = "ap-northeast-1"
}

#ネットワークの作成
resource "aws_vpc" "main" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "Main"
    }
}

#サブネットの作成
resource "aws_subnet" "public" {
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.1.0/24"
    tags = {
        Name = "Public"
    }
}

resource "aws_subnet" "private_a" {
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.2.0/24"
    tags = {
        Name = "private-A"
    }
}

resource "aws_subnet" "private_b" {
    vpc_id = aws_vpc.main.id
    cidr_block = "10.0.3.0/24"
    tags = {
        Name = "private-B"
    }
}

#インターネットゲートウェイの作成
resource "aws_internet_gateway" "gw" {
    vpc_id = aws_vpc.main.id
    tags = {
        Nmae = "Main"
    }
}

#ルートテーブルの作成
resource "aws_route_table" "main" {
    vpc_id = aws_vpc.main.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.gw.vpc_id
    }
    tags = {
        Name = "Main"
    }
}

"ルートテーブルの関連付けリソースの作成
resource "aws_main_route_table_association" "main" {
    vpc_id = aws_vpc.main.id
    route_table_id = aws_route_table.main.id
}

#セキュリティグループの作成
resource "aws_security_group" "web" {
    name = "web"
    description = "Allow Web traffic"
    vpc_id = aws_vpc.main.id
    ingress {
        description = "HTTP from Internet"
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]

    }
    ingress {
        description = "TLS from Internet"
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks = 
    }
}

