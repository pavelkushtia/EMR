#!/usr/bin/env python3
"""
Hello World EMR Application

A simple AWS EMR (Elastic MapReduce) application that demonstrates
basic EMR cluster operations using boto3.
"""

import boto3
import os
from dotenv import load_dotenv
from botocore.exceptions import ClientError, NoCredentialsError

# Load environment variables
load_dotenv()


def print_hello_world():
    """Print a simple hello world message."""
    print("=" * 60)
    print("Hello World from EMR Application!")
    print("=" * 60)
    print()


def check_aws_credentials():
    """Check if AWS credentials are configured."""
    try:
        session = boto3.Session()
        credentials = session.get_credentials()
        
        if credentials is None:
            print("⚠️  AWS credentials not found!")
            print("Please configure your AWS credentials:")
            print("  1. Set environment variables:")
            print("     - AWS_ACCESS_KEY_ID")
            print("     - AWS_SECRET_ACCESS_KEY")
            print("     - AWS_REGION (optional, defaults to us-east-1)")
            print("  2. Or use AWS CLI: aws configure")
            print("  3. Or create a .env file with your credentials")
            return False
        
        print("✅ AWS credentials found!")
        print(f"   Access Key ID: {credentials.access_key[:10]}...")
        return True
    except Exception as e:
        print(f"❌ Error checking AWS credentials: {e}")
        return False


def list_emr_clusters():
    """List all EMR clusters in the current region."""
    try:
        # Get region from environment or use default
        region = os.getenv('AWS_REGION', 'us-east-1')
        
        # Create EMR client
        emr_client = boto3.client('emr', region_name=region)
        
        print(f"\n📋 Listing EMR clusters in region: {region}")
        print("-" * 60)
        
        # List clusters
        response = emr_client.list_clusters(
            ClusterStates=['RUNNING', 'WAITING', 'STARTING', 'BOOTSTRAPPING']
        )
        
        clusters = response.get('Clusters', [])
        
        if not clusters:
            print("No active EMR clusters found.")
        else:
            print(f"Found {len(clusters)} active cluster(s):\n")
            for cluster in clusters:
                print(f"  Name: {cluster.get('Name', 'N/A')}")
                print(f"  ID: {cluster.get('Id', 'N/A')}")
                print(f"  State: {cluster.get('Status', {}).get('State', 'N/A')}")
                print(f"  Created: {cluster.get('Status', {}).get('Timeline', {}).get('CreationDateTime', 'N/A')}")
                print()
        
        return True
        
    except NoCredentialsError:
        print("❌ AWS credentials not configured!")
        return False
    except ClientError as e:
        error_code = e.response.get('Error', {}).get('Code', 'Unknown')
        error_message = e.response.get('Error', {}).get('Message', str(e))
        
        if error_code == 'AccessDenied':
            print("❌ Access denied. Please check your IAM permissions.")
        elif error_code == 'SubscriptionRequiredException':
            print("❌ EMR service not enabled for your AWS account.")
            print("   To enable EMR:")
            print("   1. Go to AWS Console: https://console.aws.amazon.com/emr/")
            print("   2. Click 'Get Started' or 'Enable EMR'")
            print("   3. Complete the subscription/enablement process")
            print("   Note: EMR is a paid service - you'll be charged for cluster usage.")
        else:
            print(f"❌ AWS API error: {error_message}")
        return False
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        return False


def get_emr_info():
    """Get information about EMR service."""
    try:
        region = os.getenv('AWS_REGION', 'us-east-1')
        emr_client = boto3.client('emr', region_name=region)
        
        print(f"\n📊 EMR Service Information")
        print("-" * 60)
        print(f"Region: {region}")
        print(f"Service: Amazon EMR (Elastic MapReduce)")
        print("\nEMR is a cloud big data platform for running large-scale")
        print("distributed data processing jobs using Apache Spark, Hadoop,")
        print("HBase, Presto, and other frameworks.")
        print()
        
        return True
    except Exception as e:
        print(f"❌ Error getting EMR info: {e}")
        return False


def create_emr_cluster(cluster_name="hello-world-cluster", instance_type="m5.xlarge", instance_count=3):
    """Create a new EMR cluster."""
    try:
        region = os.getenv('AWS_REGION', 'us-east-1')
        emr_client = boto3.client('emr', region_name=region)
        
        print(f"\n🚀 Creating EMR cluster: {cluster_name}")
        print("-" * 60)
        print(f"  Instance Type: {instance_type}")
        print(f"  Instance Count: {instance_count}")
        print(f"  Region: {region}")
        print()
        
        # Create cluster
        response = emr_client.run_job_flow(
            Name=cluster_name,
            ReleaseLabel='emr-6.15.0',  # Latest stable release
            Instances={
                'InstanceCount': instance_count,
                'KeepJobFlowAliveWhenNoSteps': True,
                'MasterInstanceType': instance_type,
                'SlaveInstanceType': instance_type,
                'TerminationProtected': False,
            },
            Applications=[
                {'Name': 'Spark'},
                {'Name': 'Hadoop'},
            ],
            JobFlowRole='EMR_DefaultRole',  # Default role
            ServiceRole='EMR_DefaultRole',  # Default service role
            VisibleToAllUsers=True,
        )
        
        cluster_id = response['JobFlowId']
        print(f"✅ Cluster creation initiated!")
        print(f"   Cluster ID: {cluster_id}")
        print(f"   Status: STARTING")
        print(f"\n💡 Monitor cluster status:")
        print(f"   aws emr describe-cluster --cluster-id {cluster_id}")
        print(f"   Or check the AWS Console: https://console.aws.amazon.com/emr/")
        print()
        
        return cluster_id
        
    except NoCredentialsError:
        print("❌ AWS credentials not configured!")
        return None
    except ClientError as e:
        error_code = e.response.get('Error', {}).get('Code', 'Unknown')
        error_message = e.response.get('Error', {}).get('Message', str(e))
        
        if error_code == 'AccessDenied':
            print("❌ Access denied. Please check your IAM permissions.")
            print("   Required permissions: elasticmapreduce:RunJobFlow")
        elif 'Role' in error_message or 'role' in error_message:
            print("❌ IAM role error. Default EMR roles may not exist.")
            print("\n   To fix this, run:")
            print("   aws emr create-default-roles")
            print("\n   This creates the required IAM roles:")
            print("   - EMR_DefaultRole (for EC2 instances)")
            print("   - EMR_DefaultRole (for EMR service)")
            print("\n   Or create them manually in IAM Console:")
            print("   https://console.aws.amazon.com/iam/")
        else:
            print(f"❌ AWS API error: {error_message}")
        return None
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        return None


def main():
    """Main function."""
    import sys
    
    print_hello_world()
    
    # Check AWS credentials
    if not check_aws_credentials():
        print("\n⚠️  Continuing without AWS credentials...")
        print("   Some features will be limited.\n")
        return
    
    # Get EMR information
    get_emr_info()
    
    # List EMR clusters
    list_emr_clusters()
    
    # Ask if user wants to create a cluster
    print("\n" + "=" * 60)
    print("Cluster Management")
    print("=" * 60)
    
    try:
        create_cluster = input("\nWould you like to create a new EMR cluster? (y/n): ").strip().lower()
        
        if create_cluster == 'y' or create_cluster == 'yes':
            cluster_name = input("Cluster name (default: hello-world-cluster): ").strip() or "hello-world-cluster"
            instance_type = input("Instance type (default: m5.xlarge): ").strip() or "m5.xlarge"
            
            try:
                instance_count = int(input("Instance count (default: 3): ").strip() or "3")
            except ValueError:
                instance_count = 3
                print("Invalid input, using default: 3")
            
            create_emr_cluster(cluster_name, instance_type, instance_count)
    except (KeyboardInterrupt, EOFError):
        print("\n\nOperation cancelled.")
    
    print("\n" + "=" * 60)
    print("Hello World EMR Application - Complete!")
    print("=" * 60)
    print("\nNext steps:")
    print("  1. Monitor your cluster status in AWS Console")
    print("  2. Submit jobs to your EMR cluster")
    print("  3. Terminate cluster when done to avoid charges")
    print("\nFor more information, visit:")
    print("  https://docs.aws.amazon.com/emr/")
    print()


if __name__ == "__main__":
    main()

