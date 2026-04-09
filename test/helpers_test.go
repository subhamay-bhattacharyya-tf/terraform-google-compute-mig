// File: test/helpers_test.go
package test

import (
	"context"
	"fmt"
	"os"
	"strings"
	"testing"
	"time"

	compute "cloud.google.com/go/compute/apiv1"
	"cloud.google.com/go/compute/apiv1/computepb"
	"github.com/stretchr/testify/require"
)

// mustEnv retrieves a required environment variable, failing the test if absent.
func mustEnv(t *testing.T, key string) string {
	t.Helper()
	v := strings.TrimSpace(os.Getenv(key))
	require.NotEmpty(t, v, "Missing required environment variable %s", key)
	return v
}

// newRegionInstanceGroupManagersClient creates an authenticated GCP Compute client
// for querying regional instance group managers.
func newRegionInstanceGroupManagersClient(t *testing.T) *compute.RegionInstanceGroupManagersClient {
	t.Helper()
	ctx := context.Background()
	client, err := compute.NewRegionInstanceGroupManagersRESTClient(ctx)
	require.NoError(t, err, "Failed to create RegionInstanceGroupManagers client")
	return client
}

// getMIGStatus returns the current status of a regional MIG.
func getMIGStatus(t *testing.T, client *compute.RegionInstanceGroupManagersClient, project, region, migName string) *computepb.InstanceGroupManager {
	t.Helper()
	ctx := context.Background()
	req := &computepb.GetRegionInstanceGroupManagerRequest{
		Project:              project,
		Region:               region,
		InstanceGroupManager: migName,
	}
	mgr, err := client.Get(ctx, req)
	require.NoError(t, err, "Failed to get MIG %s in %s/%s", migName, project, region)
	return mgr
}

// waitForMIGStable polls until all MIG instances are running or the timeout expires.
func waitForMIGStable(t *testing.T, client *compute.RegionInstanceGroupManagersClient, project, region, migName string, timeout time.Duration) {
	t.Helper()
	deadline := time.Now().Add(timeout)
	for time.Now().Before(deadline) {
		mgr := getMIGStatus(t, client, project, region, migName)
		if mgr.Status != nil && mgr.Status.IsStable != nil && *mgr.Status.IsStable {
			return
		}
		time.Sleep(15 * time.Second)
	}
	t.Logf("Warning: MIG %s did not reach stable state within %s", migName, timeout)
}

// migExists reports whether the named regional MIG exists and is accessible.
func migExists(t *testing.T, client *compute.RegionInstanceGroupManagersClient, project, region, migName string) bool {
	t.Helper()
	ctx := context.Background()
	req := &computepb.GetRegionInstanceGroupManagerRequest{
		Project:              project,
		Region:               region,
		InstanceGroupManager: migName,
	}
	_, err := client.Get(ctx, req)
	return err == nil
}

// formatMIGSelfLink constructs the expected self-link for a regional MIG.
func formatMIGSelfLink(project, region, migName string) string {
	return fmt.Sprintf("https://www.googleapis.com/compute/v1/projects/%s/regions/%s/instanceGroupManagers/%s",
		project, region, migName)
}
