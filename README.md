# Hello World EMR Application

A simple AWS EMR (Elastic MapReduce) application that demonstrates basic EMR cluster operations using boto3.

## Setup

### Quick Setup (Recommended)

Run the setup script for your platform:

**Windows (PowerShell):**
```powershell
.\setup.ps1
```

**Windows (Command Prompt):**
```cmd
setup.bat
```

**Linux/Mac:**
```bash
chmod +x setup.sh
./setup.sh
```

**Or use Python directly (cross-platform):**
```bash
python setup.py
```

The setup script will:
- Check Python version (requires 3.7+)
- Create a virtual environment (`venv`) if it doesn't exist
- Install all dependencies from `requirements.txt`

### Manual Setup

If you prefer to set up manually:

1. Create a virtual environment:
```bash
python -m venv venv
```

2. Activate the virtual environment:
   - **Windows (PowerShell):** `.\venv\Scripts\Activate.ps1`
   - **Windows (CMD):** `venv\Scripts\activate.bat`
   - **Linux/Mac:** `source venv/bin/activate`

3. Install dependencies:
```bash
pip install -r requirements.txt
```

### Configure Environment Variables

Copy the example environment file and fill in your credentials:

```bash
# Windows (PowerShell)
Copy-Item env.example .env

# Windows (CMD)
copy env.example .env

# Linux/Mac
cp env.example .env
```

Then edit `.env` and add your AWS credentials:
```
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key
AWS_REGION=us-east-1
```

**Note:** The `.env` file is ignored by git for security. You can also configure AWS credentials using:
- AWS CLI: `aws configure`
- Environment variables
- IAM roles (if running on EC2)

## Usage

Run the hello world application:

```bash
python emr_app.py
```

The application will:
1. Print a hello world message
2. Check for AWS credentials
3. Display EMR service information
4. List any active EMR clusters in your region

## Example Output

```
============================================================
Hello World from EMR Application!
============================================================

✅ AWS credentials found!
   Access Key ID: AKIAIOSFO...

📊 EMR Service Information
------------------------------------------------------------
Region: us-east-1
Service: Amazon EMR (Elastic MapReduce)

EMR is a cloud big data platform for running large-scale
distributed data processing jobs using Apache Spark, Hadoop,
HBase, Presto, and other frameworks.

📋 Listing EMR clusters in region: us-east-1
------------------------------------------------------------
No active EMR clusters found.

💡 To create a cluster, you can use the AWS Console or:
   aws emr create-cluster --name 'test-cluster' --release-label emr-6.15.0
   --instance-type m5.xlarge --instance-count 3 --use-default-roles
```

## Creating an EMR Cluster

### Using AWS CLI

```bash
aws emr create-cluster \
  --name "hello-world-cluster" \
  --release-label emr-6.15.0 \
  --instance-type m5.xlarge \
  --instance-count 3 \
  --applications Name=Spark Name=Hadoop \
  --use-default-roles
```

### Using AWS Console

1. Go to AWS EMR Console
2. Click "Create cluster"
3. Configure your cluster settings
4. Launch the cluster

## Requirements

- Python 3.7 or higher
- AWS account with EMR permissions
- boto3 (AWS SDK for Python)
- python-dotenv (for environment variable management)

## IAM Permissions

To use this application, your AWS credentials need the following permissions:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "elasticmapreduce:ListClusters",
        "elasticmapreduce:DescribeCluster"
      ],
      "Resource": "*"
    }
  ]
}
```

## Next Steps

- Create a Spark job to submit to EMR
- Set up a data processing pipeline
- Integrate with S3 for data storage
- Use EMR Serverless for serverless big data processing

## Resources

- [AWS EMR Documentation](https://docs.aws.amazon.com/emr/)
- [boto3 EMR Documentation](https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/emr.html)
- [AWS EMR Getting Started Guide](https://docs.aws.amazon.com/emr/latest/ManagementGuide/emr-gs.html)

