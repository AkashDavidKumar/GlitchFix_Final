#!/bin/bash
# Script to get latest Amazon Linux 2023 AMI IDs for different regions

echo "Getting latest Amazon Linux 2023 AMI IDs..."
echo "=========================================="

regions=("us-east-1" "us-west-2" "us-east-2" "eu-west-1" "ap-southeast-1")

echo "Replace the AMI mappings in cloudformation-template.yaml with these values:"
echo ""
echo "Mappings:"
echo "  RegionMap:"

for region in "${regions[@]}"; do
    echo "Checking region: $region"
    
    # Get latest Amazon Linux 2023 AMI ID
    ami_id=$(aws ec2 describe-images \
        --region $region \
        --owners amazon \
        --filters \
            'Name=name,Values=al2023-ami-2023*' \
            'Name=architecture,Values=x86_64' \
            'Name=virtualization-type,Values=hvm' \
        --query 'Images | sort_by(@, &CreationDate) | [-1].ImageId' \
        --output text 2>/dev/null)
    
    if [ "$ami_id" != "None" ] && [ "$ami_id" != "" ]; then
        echo "    $region:"
        echo "      AMI: $ami_id"
    else
        echo "    $region:"
        echo "      AMI: ami-placeholder-$region  # Failed to retrieve, update manually"
    fi
done

echo ""
echo "Copy and paste the above mapping section into your CloudFormation template."
echo "Note: You need AWS CLI configured with appropriate permissions."