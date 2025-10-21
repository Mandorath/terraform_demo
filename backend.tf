terraform {
  backend "http" {
    address = "https://gitlab.com/api/v4/projects/85/terraform/state/$TF_STATE_NAME"
    lock_address = "https://gitlab.com/api/v4/projects/85/terraform/state/$TF_STATE_NAME/lock"
    lock_method = "POST"
    unlock_address = "https://gitlab.com/api/v4/projects/85/terraform/state/$TF_STATE_NAME/lock"
    unlock_method = "DELETE"
    retry_wait_min = 5
    skip_cert_verification = false
    username = ""  # Replace with your GitLab username
    password = "" # Use the CLI -backend-config="password=<password_here>" or -backend-config="gitlab.config" to specify the password
  }
}
