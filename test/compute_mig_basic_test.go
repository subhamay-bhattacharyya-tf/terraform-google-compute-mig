package test

import (
	"fmt"
	"strings"
	"testing"
	"time"

	"github.com/gruntwork-io/terratest/modules/random"
	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

// TestComputeMigBasic creates a minimal regional MIG, asserts all key outputs,
// then destroys. Requires GOOGLE_CLOUD_PROJECT env var and valid GCP credentials.
func TestComputeMigBasic(t *testing.T) {
	t.Parallel()

	projectID := mustEnv(t, "GOOGLE_CLOUD_PROJECT")
	unique := strings.ToLower(random.UniqueId())
	migName := fmt.Sprintf("tt-mig-%s", unique)
	region := "us-central1"

	tfOptions := &terraform.Options{
		TerraformDir: "../examples/compute_mig/basic",
		NoColor:      true,
		Vars: map[string]interface{}{
			"project":               projectID,
			"region":                region,
			"name":                  migName,
			"machine_type":          "e2-micro",
			"network":               "default",
			"service_account_email": fmt.Sprintf("terratest-sa@%s.iam.gserviceaccount.com", projectID),
		},
	}

	defer terraform.Destroy(t, tfOptions)
	terraform.InitAndApply(t, tfOptions)

	// Allow MIG to stabilise before asserting
	time.Sleep(10 * time.Second)

	outputMigName := terraform.Output(t, tfOptions, "mig_name")
	require.Equal(t, migName, outputMigName, "mig_name output should match input name")

	outputMigID := terraform.Output(t, tfOptions, "mig_id")
	require.NotEmpty(t, outputMigID, "mig_id output must not be empty")

	outputInstanceGroup := terraform.Output(t, tfOptions, "instance_group")
	require.NotEmpty(t, outputInstanceGroup, "instance_group output must not be empty")

	outputRegion := terraform.Output(t, tfOptions, "region")
	assert.Equal(t, region, outputRegion, "region output should match input region")

	outputProject := terraform.Output(t, tfOptions, "project")
	assert.Equal(t, projectID, outputProject, "project output should match input project")

	outputTemplateID := terraform.Output(t, tfOptions, "instance_template_id")
	require.NotEmpty(t, outputTemplateID, "instance_template_id output must not be empty")
}
