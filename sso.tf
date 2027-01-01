# IAM Identity Center (AWS SSO)
# IAM Identity Centerは既にOrganizationsと統合されているため、データソースで参照
data "aws_ssoadmin_instances" "main" {}

# adminグループの作成
resource "aws_identitystore_group" "admin" {
  identity_store_id = tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0]
  display_name      = "admin"
  description       = "Administrator group - Full permissions granted"
}

# pioneerユーザの作成
resource "aws_identitystore_user" "pioneer" {
  identity_store_id = tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0]
  user_name         = "pioneer"
  display_name      = "Pioneer User"

  name {
    given_name  = "Pioneer"
    family_name = "User"
  }

  emails {
    value   = var.pioneer_email
    type    = "work"
    primary = true
  }
}

# pioneerユーザをadminグループに追加
resource "aws_identitystore_group_membership" "pioneer_admin" {
  identity_store_id = tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0]
  group_id          = aws_identitystore_group.admin.group_id
  member_id         = aws_identitystore_user.pioneer.user_id
}

# readonlyグループの作成
resource "aws_identitystore_group" "readonly" {
  identity_store_id = tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0]
  display_name      = "readonly"
  description       = "Read-only group - Read-only permissions granted"
}

# pioneerユーザをreadonlyグループに追加
resource "aws_identitystore_group_membership" "pioneer_readonly" {
  identity_store_id = tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0]
  group_id          = aws_identitystore_group.readonly.group_id
  member_id         = aws_identitystore_user.pioneer.user_id
}

# AdministratorAccessの許可セット作成
resource "aws_ssoadmin_permission_set" "administrator_access" {
  instance_arn     = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  name             = "AdministratorAccess"
  description      = "Administrator access - Full access to all AWS services"
  session_duration = "PT12H"
}

# AdministratorAccessポリシーをアタッチ
resource "aws_ssoadmin_managed_policy_attachment" "administrator_access" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# ReadOnlyAccessの許可セット作成
resource "aws_ssoadmin_permission_set" "readonly_access" {
  instance_arn     = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  name             = "ReadOnlyAccess"
  description      = "Read-only access - Read-only access to all AWS services"
  session_duration = "PT12H"
}

# ReadOnlyAccessポリシーをアタッチ
resource "aws_ssoadmin_managed_policy_attachment" "readonly_access" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# adminグループにAdministratorAccessを割り当て(マスターアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_master" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_organization.main.master_account_id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(static-prodアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_static_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.static_prod.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(static-stgアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_static_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.static_stg.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(kidsword-prodアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_kidsword_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.kidsword_prod.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(kidsword-stgアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_kidsword_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.kidsword_stg.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(multibook-prodアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_multibook_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.multibook_prod.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(multibook-stgアカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_multibook_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.multibook_stg.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(sandbox-01アカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_sandbox_01" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.sandbox_01.id
  target_type        = "AWS_ACCOUNT"
}

# adminグループにAdministratorAccessを割り当て(sandbox-02アカウント)
resource "aws_ssoadmin_account_assignment" "admin_assignment_sandbox_02" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.administrator_access.arn
  principal_id       = aws_identitystore_group.admin.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.sandbox_02.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(マスターアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_master" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_organization.main.master_account_id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(static-prodアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_static_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.static_prod.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(static-stgアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_static_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.static_stg.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(kidsword-prodアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_kidsword_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.kidsword_prod.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(kidsword-stgアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_kidsword_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.kidsword_stg.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(multibook-prodアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_multibook_prod" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.multibook_prod.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(multibook-stgアカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_multibook_stg" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.multibook_stg.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(sandbox-01アカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_sandbox_01" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.sandbox_01.id
  target_type        = "AWS_ACCOUNT"
}

# readonlyグループにReadOnlyAccessを割り当て(sandbox-02アカウント)
resource "aws_ssoadmin_account_assignment" "readonly_assignment_sandbox_02" {
  instance_arn       = tolist(data.aws_ssoadmin_instances.main.arns)[0]
  permission_set_arn = aws_ssoadmin_permission_set.readonly_access.arn
  principal_id       = aws_identitystore_group.readonly.group_id
  principal_type     = "GROUP"
  target_id          = aws_organizations_account.sandbox_02.id
  target_type        = "AWS_ACCOUNT"
}

# Identity Centerインスタンスの情報を出力
output "identity_center_instance_arn" {
  description = "IAM Identity Center instance ARN"
  value       = try(tolist(data.aws_ssoadmin_instances.main.arns)[0], null)
}

output "identity_center_identity_store_id" {
  description = "IAM Identity Center identity store ID"
  value       = try(tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0], null)
}

output "admin_group_id" {
  description = "Admin group ID"
  value       = aws_identitystore_group.admin.group_id
}

output "readonly_group_id" {
  description = "Readonly group ID"
  value       = aws_identitystore_group.readonly.group_id
}

output "pioneer_user_id" {
  description = "Pioneer user ID"
  value       = aws_identitystore_user.pioneer.user_id
}
