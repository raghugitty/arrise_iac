environment = "dev"
owner = "raghavendra"


instances = {
    bastion = {
        instance_type = "t2.micro"
        volume_size   = 8
        volume_type   = "gp3"
        public_key_path = "keys/bastion-key.pub"
        protect = true
    }
    web = {
        instance_type = "t3.small"
        volume_size   = 20
        volume_type   = "gp2"
        public_key_path = "keys/web-key.pub"
    }
    app = {
        instance_type = "t3.medium"
        volume_size   = 30
        volume_type   = "standard"
        public_key_path = "keys/app-key.pub"
    }
    worker = {
        instance_type = "t3.large"
        volume_size   = 40
        volume_type   = "io1"
        iops          = 2000
        public_key_path = "keys/worker-key.pub"
    }

    db = {
        instance_type = "t3.xlarge"
        volume_size   = 50
        volume_type   = "io2"
        public_key_path = "keys/db-key.pub"
        iops          = 3000
    }
}