package test

import (
	"fmt"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/aws/v2"
	"github.com/gruntwork-io/terratest/modules/core/v2/random"
	"github.com/gruntwork-io/terratest/modules/terraform/v2"
	"github.com/stretchr/testify/assert"
)

func TestNetwork(t *testing.T) {
	t.Parallel()

	// Cancelled when the test ends, stopping anything still running.
	ctx := t.Context()
	region := "ap-southeast-2"
	// A unique name, so parallel runs and leftovers never collide.
	name := fmt.Sprintf("tfaws-%s", strings.ToLower(random.UniqueID()))

	opts := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		TerraformDir: "../examples/basic",
		Vars: map[string]any{
			"region": region,
			"name":   name,
		},
	})

	// Always clean up, even when an assertion fails.
	defer terraform.DestroyContext(t, ctx, opts)
	terraform.InitAndApplyContext(t, ctx, opts)

	vpcID := terraform.OutputContext(t, ctx, opts, "vpc_id")
	public := terraform.OutputListContext(t, ctx, opts, "public_subnet_ids")
	private := terraform.OutputListContext(t, ctx, opts, "private_subnet_ids")

	// Public subnets route to the internet; private ones don't.
	for _, id := range public {
		assert.True(t, aws.IsPublicSubnetContext(t, ctx, id, region), id)
	}
	for _, id := range private {
		assert.False(t, aws.IsPublicSubnetContext(t, ctx, id, region), id)
	}

	// The published parameter matches the VPC that was created.
	path := terraform.OutputContext(t, ctx, opts, "parameter_path")
	published := aws.GetParameterContext(t, ctx, region, path+"/vpc_id")
	assert.Equal(t, vpcID, published)
}
