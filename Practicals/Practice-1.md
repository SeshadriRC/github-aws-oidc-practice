Absolutely! Let's do a small, real-world **GitHub Actions → AWS OIDC practical**.

We'll use your existing AWS account and GitHub account. The goal is to authenticate GitHub Actions with AWS without creating an IAM User or storing Access Keys and Secret Access Keys.

## **Practical: GitHub Actions OIDC authentication**

Beginner-friendly lab

**What we'll achieve:**

1. Create an OIDC Identity Provider in AWS IAM.
2. Create an IAM Role for GitHub Actions.
3. Configure the role's trust policy.
4. Create a GitHub Actions workflow.
5. Run the workflow and verify AWS authentication using STS.

<img width="916" height="513" alt="image" src="https://github.com/user-attachments/assets/da4cb570-2aa1-488a-8a17-c52744d5eb97" />


**For the first practical, we won't create EC2 or S3 resources.** We'll only verify that GitHub Actions can authenticate with AWS.

## **Step 1: Create a GitHub repository**

Let's use a small repository dedicated to this practical.

1. Open [GitHub – Create a new repository](https://github.com/new?utm_source=chatgpt.com).
2. Repository name: `github-aws-oidc-practice`
3. Choose **Public** or **Private**.
4. Select **Add a README file**.
5. Click **Create repository**.

## **Step 2: Create an OIDC Identity Provider in AWS**

1. Open [AWS IAM Console](https://console.aws.amazon.com/iam/?utm_source=chatgpt.com).
2. Select **Identity providers** from the left menu.
3. Click **Add provider**.
4. Enter these values:

| Field         | Value                                         |
| ------------- | --------------------------------------------- |
| Provider type | OpenID Connect                                |
| Provider URL  | `https://token.actions.githubusercontent.com` |
| Audience      | `sts.amazonaws.com`                           |

5\. Click **Add provider**.

This establishes the trust relationship between AWS and GitHub.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://aws.amazon.com.cdn.amazon.com\&sz=32)

AWS Security Blog+1



## **Step 3: Create an IAM Role**

1. In IAM, select **Roles**.
2. Click **Create role**.
3. Select **Web identity** as the trusted entity.
4. Choose:
   - Identity provider: `token.actions.githubusercontent.com`
   - Audience: `sts.amazonaws.com`
5. Enter your GitHub organization/user and repository information if prompted.
6. For now, skip adding permissions. We'll only verify authentication, so we don't need EC2 or S3 permissions.
7. Role name: `GitHub-OIDC-Practice-Role`.
8. Create the role.

Now open the newly created role and edit its **Trust relationships**.

Use this policy, replacing `YOUR_GITHUB_USERNAME` with your actual GitHub username:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::466567470934:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:YOUR_GITHUB_USERNAME/github-aws-oidc-practice:ref:refs/heads/main"
        }
      }
    }
  ]
}
```

Save the changes.

This restricts access to your specific repository and `main` branch.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.aws.amazon.com\&sz=32)

AWS Identity and Access Management+1



## **Step 4: Create a GitHub Actions workflow**

Inside your GitHub repository, create this folder structure:

```plaintext
github-aws-oidc-practice/
│
├── .github/
│   └── workflows/
│       └── oidc-test.yml
│
└── README.md
```

Add the following to `oidc-test.yml`:

```yaml

name: AWS OIDC Authentication Test

on:
  push:
    branches:
      - main

# Allow GitHub Actions to request an OIDC token.
permissions:
  id-token: write
  contents: read

jobs:
  aws-authentication:
    runs-on: ubuntu-latest

    steps:
      # Step 1: Checkout repository
      - name: Checkout Repository
        uses: actions/checkout@v4

      # Step 2: Authenticate with AWS using OIDC
      - name: Configure AWS Credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::466567470934:role/GitHub-OIDC-Practice-Role
          aws-region: ap-south-1

      # Step 3: Verify AWS identity
      - name: Verify AWS Authentication
        run: |
          aws sts get-caller-identity

```

Replace the GitHub username in your AWS trust policy and verify that the role ARN matches your actual AWS role.

The `id-token: write` permission allows the workflow to request an OIDC token; it does not itself grant AWS resource permissions.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://docs.github.com\&sz=32)



## **Step 5: Run the practical**

1. Commit and push `oidc-test.yml` to the `main` branch.
2. Open your GitHub repository.
3. Click **Actions**.
4. Open `AWS OIDC Authentication Test`.
5. Check the workflow execution.

Expected output from `aws sts get-caller-identity`:

```json
{
  "UserId": "EXAMPLE",
  "Account": "466567470934",
  "Arn": "arn:aws:sts::466567470934:assumed-role/GitHub-OIDC-Practice-Role/GitHubActions"
}
```

Practical success condition

If you see an assumed-role ARN, GitHub Actions successfully authenticated with AWS using OIDC and STS!

---
# Practicals

<img width="1917" height="595" alt="image" src="https://github.com/user-attachments/assets/f2696ef3-5cf3-4fc1-a76f-383edf5bc602" />


<img width="1917" height="775" alt="image" src="https://github.com/user-attachments/assets/2a64fcae-0970-4129-ab23-9d0c23190624" />

- uncheck the Trusted identity propagation - optional

<img width="1917" height="787" alt="image" src="https://github.com/user-attachments/assets/84f63187-62b7-46e6-80ac-91e962600653" />

- created
  
<img width="1917" height="767" alt="image" src="https://github.com/user-attachments/assets/ba1f7e84-f327-4513-afbd-7a90bdc7ccbc" />

<img width="1917" height="777" alt="image" src="https://github.com/user-attachments/assets/896dd8e3-031e-4230-b738-65d5f6a84720" />

**Step 3: Create an IAM Role**

<img width="1917" height="862" alt="image" src="https://github.com/user-attachments/assets/c021c904-b283-4ab2-b319-f9c1762ec3f7" />

- Only mentioned username as organization name remaining all optional, so leave it

<img width="1917" height="797" alt="image" src="https://github.com/user-attachments/assets/8f9a3bad-e834-4e06-843b-fefc0511d124" />

- Don't assign policy, just click next

<img width="1913" height="806" alt="image" src="https://github.com/user-attachments/assets/9cc7abb0-7506-42c8-ba18-a63d18e4c871" />

- Name the role

<img width="1917" height="852" alt="image" src="https://github.com/user-attachments/assets/8a66e46f-2ed8-463c-80e8-2c063d18519a" />

<img width="1915" height="478" alt="image" src="https://github.com/user-attachments/assets/02305cc5-b9fb-43b0-b449-848fe40c7321" />


<img width="1917" height="720" alt="image" src="https://github.com/user-attachments/assets/ab7ed4a3-6aa0-4908-9153-a384b879cb40" />

- Edit its Trust relationships.

```yml
{
	"Version": "2012-10-17",
	"Statement": [
		{
			"Effect": "Allow",
			"Principal": {
				"Federated": "arn:aws:iam::466567470934:oidc-provider/token.actions.githubusercontent.com"
			},
			"Action": "sts:AssumeRoleWithWebIdentity",
			"Condition": {
				"StringEquals": {
					"token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
					"token.actions.githubusercontent.com:sub": "repo:SeshadriRC/github-aws-oidc-practice:ref:refs/heads/main"
				}
			}
		}
	]
}
```

<img width="1917" height="606" alt="image" src="https://github.com/user-attachments/assets/b587a9a2-2742-4323-80c5-1b0e4b1c3ab3" />


Step 4: Create a GitHub Actions workflow
