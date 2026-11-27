module "registry" {
  source = "./registry"
}

# Pass the managed registry URL so a clean apply creates ECR before the task definition.
module "production" {
  source       = "./production"
  registry_url = module.registry.ecr_repository_url
}
