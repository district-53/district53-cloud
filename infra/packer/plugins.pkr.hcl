packer {
  required_plugins {
    amazon = {
      version = ">= 1.8.4"
      source  = "github.com/hashicorp/amazon"
    }
  }
}
